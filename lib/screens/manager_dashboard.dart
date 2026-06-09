/// Dashboard principal para Gerentes.
///
/// Exibe cards de resumo e navegação para funcionalidades.
library;

import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/revenue_cat_service.dart';
import '../utils/constants.dart';
import '../utils/routes.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/premium_badge.dart';

class ManagerDashboard extends StatefulWidget {
  const ManagerDashboard({super.key});

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();

  String get _userId => _authService.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    RevenueCatService.refreshPremiumStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Painel do Gerente'),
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
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.profile);
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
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
                const Text(
                  'Visão Geral',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.1,
                  children: [
                    StreamBuilder(
                      stream: _firestoreService.employeesStream(_userId),
                      builder: (context, snapshot) {
                        final count = snapshot.data?.length ?? 0;

                        return DashboardCard(
                          icon: Icons.people_alt_rounded,
                          title: AppStrings.totalEmployees,
                          value: count.toString(),
                          color: AppColors.primaryLight,
                          onTap: () {
                            Navigator.pushNamed(context, AppRoutes.employees);
                          },
                        );
                      },
                    ),

                    FutureBuilder<int>(
                      future: _firestoreService.countShifts(_userId),
                      builder: (context, snapshot) {
                        return DashboardCard(
                          icon: Icons.calendar_month_rounded,
                          title: AppStrings.totalShifts,
                          value: (snapshot.data ?? 0).toString(),
                          color: AppColors.accentLight,
                          onTap: () {},
                        );
                      },
                    ),

                    FutureBuilder<int>(
                      future: _firestoreService.countPendingTimeOff(_userId),
                      builder: (context, snapshot) {
                        final pending = snapshot.data ?? 0;

                        return DashboardCard(
                          icon: Icons.access_time_rounded,
                          title: AppStrings.pendingRequests,
                          value: pending.toString(),
                          color: pending > 0
                              ? AppColors.warning
                              : AppColors.success,
                          onTap: () {
                            Navigator.pushNamed(context, AppRoutes.timeOff);
                          },
                        );
                      },
                    ),

                    StreamBuilder(
                      stream: _firestoreService.noticesStream(_userId),
                      builder: (context, snapshot) {
                        final count = snapshot.data?.length ?? 0;

                        return DashboardCard(
                          icon: Icons.campaign_rounded,
                          title: AppStrings.notices,
                          value: count.toString(),
                          color: AppColors.info,
                          onTap: () {
                            Navigator.pushNamed(context, AppRoutes.notices);
                          },
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xl),

                const Text(
                  'Ações Rápidas',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                _buildActionTile(
                  title: 'Criar Escala',
                  icon: Icons.add_circle_outline_rounded,
                  color: AppColors.primaryLight,
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.createShift);
                  },
                ),

                _buildActionTile(
                  title: 'Gerenciar Funcionários',
                  icon: Icons.manage_accounts_rounded,
                  color: AppColors.accentLight,
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.employees);
                  },
                ),

                _buildActionTile(
                  title: 'Acessar Área Premium',
                  icon: Icons.star_rounded,
                  color: AppColors.warning,
                  onTap: () async {
                    await Navigator.pushNamed(context, AppRoutes.premium);
                    await RevenueCatService.refreshPremiumStatus();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: color.withAlpha(30),
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(
            icon,
            color: color,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.textHint,
        ),
        onTap: onTap,
      ),
    );
  }
}