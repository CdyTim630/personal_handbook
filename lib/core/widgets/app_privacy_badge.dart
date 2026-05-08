import 'package:flutter/cupertino.dart';

import '../../domain/models/city_fragment.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppPrivacyBadge extends StatelessWidget {
  final FragmentVisibility visibility;
  final bool compact;

  const AppPrivacyBadge({
    super.key,
    required this.visibility,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (visibility) {
      FragmentVisibility.public => (
          '公開',
          CupertinoIcons.globe,
          AppColors.success
        ),
      FragmentVisibility.friends => (
          '朋友',
          CupertinoIcons.person_2_fill,
          AppColors.info
        ),
      FragmentVisibility.private => (
          '私人',
          CupertinoIcons.lock_fill,
          AppColors.textSecondary
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : AppSpacing.sm + 2,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 10 : 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.tag.copyWith(
              color: color,
              fontSize: compact ? 10 : 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
