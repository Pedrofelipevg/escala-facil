/// Tela Premium.
///
/// Exibe os benefícios da assinatura e integra com RevenueCat para compra.
library;

import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../services/revenue_cat_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/gradient_button.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  bool _isLoading = true;
  bool _isPremium = false;
  List<Package> _packages = [];

  @override
  void initState() {
    super.initState();
    _loadRevenueCatData();
  }

  Future<void> _loadRevenueCatData() async {
    setState(() => _isLoading = true);

    final isPremium = await RevenueCatService.refreshPremiumStatus();
    final packages = await RevenueCatService.getPackages();

    if (!mounted) return;

    setState(() {
      _isPremium = isPremium;
      _packages = packages;
      _isLoading = false;
    });
  }

  Future<void> _purchasePackage(Package package) async {
    setState(() => _isLoading = true);

    try {
      final success = await RevenueCatService.purchasePackage(package);
      final premiumAtualizado = await RevenueCatService.refreshPremiumStatus();

      if (!mounted) return;

      if (success || premiumAtualizado) {
        setState(() {
          _isPremium = true;
          _isLoading = false;
        });

        showAppSnackBar(
          context,
          'Plano Premium ativado com sucesso!',
        );

        await showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              title: const Row(
                children: [
                  Icon(
                    Icons.verified_rounded,
                    color: AppColors.success,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Premium Ativo',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ],
              ),
              content: const Text(
                'Sua compra foi simulada com sucesso. O plano Premium foi liberado no app.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Continuar'),
                ),
              ],
            );
          },
        );
      } else {
        setState(() => _isLoading = false);

        showAppSnackBar(
          context,
          'Compra concluída, mas o entitlement premium não foi liberado.',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      showAppSnackBar(
        context,
        'Erro na compra: $e',
        isError: true,
      );
    }
  }

  Future<void> _restorePurchases() async {
    setState(() => _isLoading = true);

    try {
      final success = await RevenueCatService.restorePurchases();
      final premiumAtualizado = await RevenueCatService.refreshPremiumStatus();

      if (!mounted) return;

      if (success || premiumAtualizado) {
        setState(() {
          _isPremium = true;
          _isLoading = false;
        });

        showAppSnackBar(
          context,
          'Compras restauradas com sucesso!',
        );
      } else {
        setState(() => _isLoading = false);

        showAppSnackBar(
          context,
          'Nenhuma compra Premium encontrada.',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      showAppSnackBar(
        context,
        'Erro ao restaurar compras.',
        isError: true,
      );
    }
  }

  Future<void> _cancelPremiumForTest() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.redAccent,
              ),
              SizedBox(width: 8),
              Text(
                'Cancelar Premium?',
                style: TextStyle(color: AppColors.textPrimary),
              ),
            ],
          ),
          content: const Text(
            'Isso vai desativar o Premium apenas para teste e voltar o app para o plano Básico.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Não'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Sim, cancelar',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await RevenueCatService.cancelPremiumForTest();

    if (!mounted) return;

    setState(() {
      _isPremium = false;
    });

    showAppSnackBar(
      context,
      'Premium cancelado para teste. O app voltou para o plano Básico.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EscalaFácil Premium'),
      ),

      // BOTÃO FIXO NO RODAPÉ QUANDO ESTIVER PREMIUM
      bottomNavigationBar: _isPremium
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border(
                    top: BorderSide(
                      color: Colors.redAccent.withAlpha(80),
                    ),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _cancelPremiumForTest,
                    icon: const Icon(Icons.cancel_rounded),
                    label: const Text('Cancelar Premium - Teste'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,

      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: _isPremium
                            ? const LinearGradient(
                                colors: [
                                  AppColors.success,
                                  AppColors.primaryLight,
                                ],
                              )
                            : AppColors.primaryGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (_isPremium
                                    ? AppColors.success
                                    : AppColors.warning)
                                .withAlpha(80),
                            blurRadius: 40,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Icon(
                        _isPremium
                            ? Icons.verified_rounded
                            : Icons.star_rounded,
                        size: 70,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    if (_isPremium) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.success.withAlpha(25),
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(
                            color: AppColors.success.withAlpha(120),
                          ),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.workspace_premium_rounded,
                              color: AppColors.success,
                              size: 56,
                            ),
                            SizedBox(height: AppSpacing.md),
                            Text(
                              'Plano Premium Ativo',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.success,
                              ),
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Text(
                              'Sua assinatura foi reconhecida e os recursos pagos estão liberados.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(
                            color: AppColors.success.withAlpha(80),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.success,
                            ),
                            SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                'Prova visual: seu plano está como Premium PRO Ativo.',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxl),
                    ] else ...[
                      const Text(
                        'Desbloqueie o máximo poder!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      _buildBenefitItem(
                        Icons.group_add_rounded,
                        'Funcionários Ilimitados',
                        'Gerencie quantas pessoas precisar.',
                      ),
                      _buildBenefitItem(
                        Icons.analytics_rounded,
                        'Relatórios Avançados',
                        'Insights sobre horas trabalhadas.',
                      ),
                      _buildBenefitItem(
                        Icons.history_rounded,
                        'Histórico Completo',
                        'Acesse escalas de meses anteriores.',
                      ),
                      _buildBenefitItem(
                        Icons.import_export_rounded,
                        'Exportação Futura',
                        'Exporte dados para PDF ou Excel em breve.',
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      if (_packages.isEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withAlpha(20),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: AppColors.warning.withAlpha(50),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: AppColors.warning,
                              ),
                              SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  'Nenhum pacote encontrado. Verifique se a Offering default está configurada no RevenueCat e se o produto está vinculado ao entitlement premium.',
                                  style: TextStyle(
                                    color: AppColors.warning,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        for (final pkg in _packages)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: GradientButton(
                              text:
                                  'Assinar por ${pkg.storeProduct.priceString}',
                              onPressed: () => _purchasePackage(pkg),
                              icon: Icons.workspace_premium_rounded,
                            ),
                          ),
                      ],

                      const SizedBox(height: AppSpacing.lg),

                      TextButton(
                        onPressed: _restorePurchases,
                        child: const Text(
                          'Restaurar Compras',
                          style: TextStyle(
                            color: AppColors.textHint,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildBenefitItem(IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.warning.withAlpha(20),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              icon,
              color: AppColors.warning,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}