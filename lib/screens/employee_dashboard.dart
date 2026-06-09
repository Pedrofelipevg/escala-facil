/// Dashboard principal para Funcionários.
///
/// Exibe o próximo turno, avisos e opções para ver escalas e folgas.
library;

import 'package:flutter/material.dart';
import '../models/shift_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/revenue_cat_service.dart';
import '../utils/constants.dart';
import '../utils/routes.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/premium_badge.dart';
import '../widgets/shift_card.dart';

class EmployeeDashboard extends StatefulWidget {
  const EmployeeDashboard({super.key});

  @override
  State<EmployeeDashboard> createState() => _EmployeeDashboardState();
}

class _EmployeeDashboardState extends State<EmployeeDashboard> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  bool _isPremium = false;

  String get _userEmail => _authService.currentUser?.email ?? '';

  @override
  void initState() {
    super.initState();
    _checkPremiumStatus();
  }

  Future<void> _checkPremiumStatus() async {
    final premium = await RevenueCatService.isPremium();
    if (mounted) {
      setState(() => _isPremium = premium);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Meu Painel'),
            const SizedBox(width: 8),
            ValueListenableBuilder<bool>(
  valueListenable: RevenueCatService.premiumNotifier,
  builder: (context, isPremium, _) {
    return PremiumBadge(isPremium: isPremium);
  },
),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_rounded),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: RefreshIndicator(
         onRefresh: () async {
  await RevenueCatService.refreshPremiumStatus();
  if (mounted) setState(() {});
},
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Próximos turnos (mostrando o mais recente)
                const Text(
                  'Meu Próximo Turno',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                StreamBuilder<List<ShiftModel>>(
                  stream: _firestoreService.myShiftsStream(_userEmail),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final shifts = snapshot.data ?? [];
                    // Filtrar para turnos de hoje em diante e ordenar
                    final upcomingShifts = shifts.where((s) {
                      final now = DateTime.now();
                      final today = DateTime(now.year, now.month, now.day);
                      return !s.date.isBefore(today);
                    }).toList();

                    if (upcomingShifts.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: AppColors.surfaceLight),
                        ),
                        child: const Center(
                          child: Text(
                            'Nenhum turno agendado.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      );
                    }

                    // Pega o primeiro (mais próximo)
                    final nextShift = upcomingShifts.first;
                    return ShiftCard(
                      shift: nextShift,
                      showEmployeeName: false,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xl),

                const Text(
                  'Navegação',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Grid de Cards
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.1,
                  children: [
                    DashboardCard(
                      icon: Icons.calendar_month_rounded,
                      title: 'Minha Escala',
                      value: 'Ver todas',
                      color: AppColors.primaryLight,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.myShifts),
                    ),
                    DashboardCard(
                      icon: Icons.beach_access_rounded,
                      title: 'Pedir Folga',
                      value: 'Solicitar',
                      color: AppColors.warning,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.timeOff),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // Card de Avisos
                const Text(
                  'Mural de Avisos',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: AppColors.info.withAlpha(30),
                    ),
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.info.withAlpha(25),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const Icon(Icons.campaign_rounded, color: AppColors.info, size: 24),
                    ),
                    title: const Text(
                      'Ver Avisos da Equipe',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textHint,
                    ),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.notices),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
