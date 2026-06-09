/// Selo (badge) Premium reutilizável.
///
/// Exibe um selo animado com gradiente dourado para diferenciar
/// usuários Premium de usuários do plano Básico.
library;

import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Tamanho do badge Premium.
enum PremiumBadgeSize {
  /// Badge compacto para AppBar e listas.
  small,

  /// Badge médio para cards e seções.
  medium,

  /// Badge grande para tela de perfil.
  large,
}

class PremiumBadge extends StatefulWidget {
  /// Se `true`, exibe o selo "PRO". Se `false`, exibe "Básico".
  final bool isPremium;

  /// Tamanho do badge.
  final PremiumBadgeSize size;

  const PremiumBadge({
    super.key,
    required this.isPremium,
    this.size = PremiumBadgeSize.small,
  });

  @override
  State<PremiumBadge> createState() => _PremiumBadgeState();
}

class _PremiumBadgeState extends State<PremiumBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _shimmerAnimation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );

    if (widget.isPremium) {
      _shimmerController.repeat();
    }
  }

  @override
  void didUpdateWidget(PremiumBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPremium && !_shimmerController.isAnimating) {
      _shimmerController.repeat();
    } else if (!widget.isPremium && _shimmerController.isAnimating) {
      _shimmerController.stop();
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = _getConfig();

    if (widget.isPremium) {
      return AnimatedBuilder(
        animation: _shimmerAnimation,
        builder: (context, child) {
          return _buildPremiumBadge(config);
        },
      );
    }

    return _buildBasicBadge(config);
  }

  Widget _buildPremiumBadge(_BadgeConfig config) {
    return Container(
      padding: config.padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFD700), // Dourado
            Color(0xFFFFA500), // Laranja dourado
            Color(0xFFFFD700), // Dourado
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(config.borderRadius),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD700).withAlpha(60),
            blurRadius: config.size == PremiumBadgeSize.large ? 12 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Shimmer overlay
          if (_shimmerController.isAnimating)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(config.borderRadius),
                child: AnimatedBuilder(
                  animation: _shimmerAnimation,
                  builder: (context, _) {
                    return ShaderMask(
                      shaderCallback: (bounds) {
                        return LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: const [
                            Colors.transparent,
                            Colors.white24,
                            Colors.transparent,
                          ],
                          stops: [
                            _shimmerAnimation.value - 0.3,
                            _shimmerAnimation.value,
                            _shimmerAnimation.value + 0.3,
                          ].map((s) => s.clamp(0.0, 1.0)).toList(),
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.srcATop,
                      child: Container(color: Colors.white),
                    );
                  },
                ),
              ),
            ),
          // Content
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                color: const Color(0xFF5D3A00),
                size: config.iconSize,
              ),
              SizedBox(width: config.spacing),
              Text(
                'PRO',
                style: TextStyle(
                  fontSize: config.fontSize,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF5D3A00),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBasicBadge(_BadgeConfig config) {
    return Container(
      padding: config.padding,
      decoration: BoxDecoration(
        color: AppColors.surfaceLight.withAlpha(120),
        borderRadius: BorderRadius.circular(config.borderRadius),
        border: Border.all(
          color: AppColors.textHint.withAlpha(40),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shield_outlined,
            color: AppColors.textSecondary,
            size: config.iconSize,
          ),
          SizedBox(width: config.spacing),
          Text(
            'Básico',
            style: TextStyle(
              fontSize: config.fontSize,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  _BadgeConfig _getConfig() {
    return switch (widget.size) {
      PremiumBadgeSize.small => _BadgeConfig(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          fontSize: 10,
          iconSize: 13,
          spacing: 3,
          borderRadius: AppRadius.full,
          size: PremiumBadgeSize.small,
        ),
      PremiumBadgeSize.medium => _BadgeConfig(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          fontSize: 12,
          iconSize: 16,
          spacing: 4,
          borderRadius: AppRadius.full,
          size: PremiumBadgeSize.medium,
        ),
      PremiumBadgeSize.large => _BadgeConfig(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          fontSize: 14,
          iconSize: 20,
          spacing: 6,
          borderRadius: AppRadius.full,
          size: PremiumBadgeSize.large,
        ),
    };
  }
}

class _BadgeConfig {
  final EdgeInsets padding;
  final double fontSize;
  final double iconSize;
  final double spacing;
  final double borderRadius;
  final PremiumBadgeSize size;

  const _BadgeConfig({
    required this.padding,
    required this.fontSize,
    required this.iconSize,
    required this.spacing,
    required this.borderRadius,
    required this.size,
  });
}
