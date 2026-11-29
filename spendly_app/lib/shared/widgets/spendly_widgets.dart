import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';

class SpendlyCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;

  const SpendlyCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryNavy.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: card,
    );
  }
}

class SpendlyHeroCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SpendlyHeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.primaryNavy,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryNavy.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class SpendlyIcons {
  static IconData byName(String name) {
    switch (name) {
      case 'utensils':
        return Icons.restaurant_rounded;
      case 'coffee':
        return Icons.local_cafe_rounded;
      case 'car':
        return Icons.directions_car_rounded;
      case 'wifi':
        return Icons.wifi_rounded;
      case 'book':
        return Icons.menu_book_rounded;
      case 'briefcase':
        return Icons.work_rounded;
      case 'award':
        return Icons.emoji_events_rounded;
      case 'piggy_bank':
        return Icons.savings_rounded;
      case 'shield':
        return Icons.verified_user_rounded;
      case 'laptop':
        return Icons.laptop_mac_rounded;
      case 'graduation_cap':
        return Icons.school_rounded;
      default:
        return Icons.account_balance_wallet_rounded;
    }
  }
}

void showSpendlySnack(
  BuildContext context,
  String msg, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg, style: GoogleFonts.inter(fontSize: 12.5)),
      backgroundColor: isError ? AppColors.danger : AppColors.primaryNavy,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
