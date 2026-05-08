import 'package:flutter/cupertino.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

enum AppButtonStyle { filled, outlined, ghost }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonStyle style;
  final IconData? icon;
  final bool fullWidth;
  final Color? color;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.style = AppButtonStyle.filled,
    this.icon,
    this.fullWidth = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    final base = color ?? AppColors.primary;

    final bg = switch (style) {
      AppButtonStyle.filled => disabled ? base.withValues(alpha: 0.4) : base,
      AppButtonStyle.outlined => AppColors.surface,
      AppButtonStyle.ghost => AppColors.transparent,
    };

    final fg = switch (style) {
      AppButtonStyle.filled => AppColors.surface,
      AppButtonStyle.outlined => base,
      AppButtonStyle.ghost => base,
    };

    final border = style == AppButtonStyle.outlined
        ? Border.all(color: base, width: 1.2)
        : null;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: Container(
        width: fullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md + 2,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: border,
        ),
        child: Row(
          mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: fg, size: 18),
              const SizedBox(width: AppSpacing.sm),
            ],
            Text(text, style: AppTextStyles.button.copyWith(color: fg)),
          ],
        ),
      ),
    );
  }
}
