import 'package:flutter/cupertino.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? color;
  final bool selected;
  final VoidCallback? onTap;
  final bool tonal;

  const AppChip({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.selected = false,
    this.onTap,
    this.tonal = true,
  });

  @override
  Widget build(BuildContext context) {
    final base = color ?? AppColors.primary;
    final bg = selected
        ? base
        : tonal
            ? base.withValues(alpha: 0.10)
            : AppColors.surface;
    final fg = selected
        ? AppColors.surface
        : tonal
            ? base
            : AppColors.textPrimary;
    final border = selected
        ? null
        : Border.all(
            color: tonal ? base.withValues(alpha: 0.0) : AppColors.divider,
            width: 1,
          );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md + 2,
          vertical: AppSpacing.sm + 1,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: border,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: fg, size: 14),
              const SizedBox(width: 6),
            ],
            Text(label, style: AppTextStyles.tag.copyWith(color: fg)),
          ],
        ),
      ),
    );
  }
}
