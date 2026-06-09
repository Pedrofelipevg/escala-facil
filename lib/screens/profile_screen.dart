/// Tela de Perfil do Usuário.
///
/// Exibe as informações do usuário atual e permite fazer logout.
library;

import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/revenue_cat_service.dart';
import '../utils/constants.dart';
import '../utils/routes.dart';
import '../widgets/gradient_button.dart';
import '../widgets/premium_badge.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  bool _isLoading = false;
  bool _isPremium = false;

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

  Future<void> _handleLogout() async {
    setState(() => _isLoading = true);
    try {
      await _authService.signOut();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Não autenticado')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Perfil'),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: FutureBuilder<UserModel?>(
          future: _firestoreService.getUser(user.uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            
            final userData = snapshot.data;
            final name = userData?.name ?? 'Usuário';
            final initials = name.isNotEmpty ? name.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase() : '?';

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: AppSpacing.md),
                  
                  // Avatar
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(80),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Nome
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Selo Premium / Básico
                 ValueListenableBuilder<bool>(
  valueListenable: RevenueCatService.premiumNotifier,
  builder: (context, isPremium, _) {
    return PremiumBadge(
      isPremium: isPremium,
      size: PremiumBadgeSize.large,
    );
  },
),
                  const SizedBox(height: AppSpacing.sm),

                  // Tipo
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: userData?.isManager == true ? AppColors.primary.withAlpha(30) : AppColors.accent.withAlpha(30),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      userData?.isManager == true ? 'Gerente' : 'Funcionário',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: userData?.isManager == true ? AppColors.primaryLight : AppColors.accentLight,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Informações Adicionais (Cards)
                  _buildInfoTile(
                    icon: Icons.email_outlined,
                    title: 'E-mail',
                    value: userData?.email ?? user.email ?? '-',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildInfoTile(
                    icon: Icons.calendar_today_outlined,
                    title: 'Membro desde',
                    value: userData != null 
                        ? '${userData.createdAt.day.toString().padLeft(2, '0')}/${userData.createdAt.month.toString().padLeft(2, '0')}/${userData.createdAt.year}'
                        : '-',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ValueListenableBuilder<bool>(
  valueListenable: RevenueCatService.premiumNotifier,
  builder: (context, isPremium, _) {
    return _buildInfoTile(
      icon: isPremium ? Icons.workspace_premium_rounded : Icons.shield_outlined,
      title: 'Plano',
      value: isPremium ? 'Premium PRO Ativo' : 'Básico',
    );
  },
),
                  const SizedBox(height: AppSpacing.xxl),

                  // Logout
                  GradientButton(
                    text: AppStrings.logout,
                    icon: Icons.logout_rounded,
                    isLoading: _isLoading,
                    onPressed: _handleLogout,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoTile({required IconData icon, required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textHint, size: 24),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
