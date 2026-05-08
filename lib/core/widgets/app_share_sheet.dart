import 'package:flutter/cupertino.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppShareOption {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const AppShareOption({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });
}

Future<void> showAppShareSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<AppShareOption> primary,
  List<AppShareOption> secondary = const [],
}) {
  return showCupertinoModalPopup<void>(
    context: context,
    builder: (ctx) => Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.md),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Column(
                children: [
                  Text(title, style: AppTextStyles.cardTitle),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppTextStyles.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg),
                itemCount: primary.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.md),
                itemBuilder: (_, i) =>
                    _PrimaryShareTile(option: primary[i]),
              ),
            ),
            if (secondary.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const _Divider(),
              ...secondary.map((s) => _SecondaryShareRow(option: s)),
            ],
            const SizedBox(height: AppSpacing.sm),
            const _Divider(),
            CupertinoButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('取消'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PrimaryShareTile extends StatelessWidget {
  final AppShareOption option;
  const _PrimaryShareTile({required this.option});

  @override
  Widget build(BuildContext context) {
    final color = option.color ?? AppColors.primary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.of(context).pop();
        option.onTap();
      },
      child: SizedBox(
        width: 78,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(option.icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              option.label,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondaryShareRow extends StatelessWidget {
  final AppShareOption option;
  const _SecondaryShareRow({required this.option});

  @override
  Widget build(BuildContext context) {
    final color = option.color ?? AppColors.textPrimary;
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () {
        Navigator.of(context).pop();
        option.onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Icon(option.icon, color: color, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                option.label,
                style: AppTextStyles.body.copyWith(color: color),
              ),
            ),
            const Icon(
              CupertinoIcons.chevron_right,
              size: 14,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.5,
      color: AppColors.divider.withValues(alpha: 0.6),
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    );
  }
}
