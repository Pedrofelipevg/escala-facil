/// Tela "Minha Escala".
///
/// Exibe a lista de turnos do funcionário logado usando um calendário.
library;

import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/shift_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../widgets/shift_card.dart';

class MyShiftsScreen extends StatefulWidget {
  const MyShiftsScreen({super.key});

  @override
  State<MyShiftsScreen> createState() => _MyShiftsScreenState();
}

class _MyShiftsScreenState extends State<MyShiftsScreen> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();

  String get _userEmail => _authService.currentUser?.email ?? '';

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  // Agrupa os turnos por dia para o calendário
  Map<DateTime, List<ShiftModel>> _groupShifts(List<ShiftModel> shifts) {
    final Map<DateTime, List<ShiftModel>> data = {};
    for (var shift in shifts) {
      final date = DateTime(shift.date.year, shift.date.month, shift.date.day);
      if (data[date] == null) data[date] = [];
      data[date]!.add(shift);
    }
    return data;
  }

  List<ShiftModel> _getShiftsForDay(DateTime day, Map<DateTime, List<ShiftModel>> groupedShifts) {
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return groupedShifts[normalizedDay] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha Escala'),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: StreamBuilder<List<ShiftModel>>(
          stream: _firestoreService.myShiftsStream(_userEmail),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final shifts = snapshot.data ?? [];
            final groupedShifts = _groupShifts(shifts);

            final selectedShifts = _selectedDay != null 
                ? _getShiftsForDay(_selectedDay!, groupedShifts)
                : [];

            return Column(
              children: [
                Container(
                  color: AppColors.surface,
                  child: TableCalendar<ShiftModel>(
                    firstDay: DateTime.now().subtract(const Duration(days: 365)),
                    lastDay: DateTime.now().add(const Duration(days: 365)),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                    },
                    eventLoader: (day) => _getShiftsForDay(day, groupedShifts),
                    calendarStyle: const CalendarStyle(
                      todayDecoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      markerDecoration: BoxDecoration(
                        color: AppColors.warning,
                        shape: BoxShape.circle,
                      ),
                    ),
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: selectedShifts.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.calendar_today_rounded, size: 64, color: AppColors.textHint),
                              SizedBox(height: AppSpacing.md),
                              Text(
                                'Sem turnos agendados para este dia.',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          itemCount: selectedShifts.length,
                          itemBuilder: (context, index) {
                            return ShiftCard(
                              shift: selectedShifts[index],
                              showEmployeeName: false,
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
