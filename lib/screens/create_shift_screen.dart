/// Tela de Criação de Escala.
///
/// Permite ao gerente criar um turno para um funcionário.
library;

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/employee_model.dart';
import '../models/shift_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/gradient_button.dart';

class CreateShiftScreen extends StatefulWidget {
  const CreateShiftScreen({super.key});

  @override
  State<CreateShiftScreen> createState() => _CreateShiftScreenState();
}

class _CreateShiftScreenState extends State<CreateShiftScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  final _obsController = TextEditingController();

  String get _managerId => _authService.currentUser?.uid ?? '';

  List<EmployeeModel> _employees = [];
  EmployeeModel? _selectedEmployee;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  bool _isLoading = false;
  bool _isLoadingEmployees = true;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  @override
  void dispose() {
    _obsController.dispose();
    super.dispose();
  }

  Future<void> _loadEmployees() async {
    try {
      final emps = await _firestoreService.getEmployees(_managerId);
      if (mounted) {
        setState(() {
          _employees = emps;
          _isLoadingEmployees = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingEmployees = false);
        showAppSnackBar(context, 'Erro ao carregar funcionários', isError: true);
      }
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      selectableDayPredicate: (DateTime val) {
        return val.weekday != DateTime.sunday; // Domingo não há expediente
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  Future<void> _saveShift() async {
    if (_selectedEmployee == null) {
      showAppSnackBar(context, 'Selecione um funcionário', isError: true);
      return;
    }

    if (_selectedDate.weekday == DateTime.saturday) {
      if (_endTime.hour > 12 || (_endTime.hour == 12 && _endTime.minute > 0) || _startTime.hour >= 12) {
        showAppSnackBar(context, 'Aos sábados, o expediente é apenas até as 12:00', isError: true);
        return;
      }
    }

    setState(() => _isLoading = true);
    try {
      final shift = ShiftModel(
        id: const Uuid().v4(),
        employeeId: _selectedEmployee!.email, // Usando email como ID do funcionário para consulta
        employeeName: _selectedEmployee!.name,
        date: _selectedDate,
        startTime: formatTime(_startTime),
        endTime: formatTime(_endTime),
        observation: _obsController.text.trim(),
        managerId: _managerId,
        createdAt: DateTime.now(),
      );

      await _firestoreService.addShift(shift);
      
      if (!mounted) return;
      showAppSnackBar(context, 'Turno criado com sucesso!');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, 'Erro ao criar turno.', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Criar Escala'),
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: _isLoadingEmployees 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Funcionário', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<EmployeeModel>(
                    initialValue: _selectedEmployee,
                    hint: const Text('Selecione um funcionário'),
                    decoration: const InputDecoration(),
                    dropdownColor: AppColors.surfaceLight,
                    items: _employees.map((emp) {
                      return DropdownMenuItem(
                        value: emp,
                        child: Text(emp.name, style: const TextStyle(color: AppColors.textPrimary)),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedEmployee = val),
                    validator: (val) => val == null ? 'Obrigatório' : null,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  const Text('Data', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppSpacing.xs),
                  InkWell(
                    onTap: _selectDate,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.surfaceLight),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, color: AppColors.primaryLight),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            formatDateWithDay(_selectedDate),
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Início', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                            const SizedBox(height: AppSpacing.xs),
                            InkWell(
                              onTap: () => _selectTime(true),
                              child: Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                  border: Border.all(color: AppColors.surfaceLight),
                                ),
                                alignment: Alignment.center,
                                child: Text(formatTime(_startTime), style: const TextStyle(color: AppColors.textPrimary, fontSize: 16)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Fim', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                            const SizedBox(height: AppSpacing.xs),
                            InkWell(
                              onTap: () => _selectTime(false),
                              child: Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                  border: Border.all(color: AppColors.surfaceLight),
                                ),
                                alignment: Alignment.center,
                                child: Text(formatTime(_endTime), style: const TextStyle(color: AppColors.textPrimary, fontSize: 16)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  const Text('Observação (Opcional)', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppSpacing.xs),
                  CustomTextField(
                    controller: _obsController,
                    label: 'Adicione notas para o turno',
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  GradientButton(
                    text: 'Criar Escala',
                    icon: Icons.check_circle_outline_rounded,
                    isLoading: _isLoading,
                    onPressed: _saveShift,
                  ),
                ],
              ),
            ),
          ),
      ),
    );
  }
}
