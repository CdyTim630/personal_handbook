import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';

import '../../data/mock/mock_themes.dart';
import '../../domain/models/city_fragment.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_chip.dart';

class CityFragmentCard extends StatelessWidget {
  final CityFragment fragment;
  final VoidCallback? onTap;
  final bool compact;

  const CityFragmentCard({
    super.key,
    required this.fragment,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.05),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(
            color: AppColors.divider.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (fragment.imageUrl != null) _image(),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(),
                  const SizedBox(height: AppSpacing.sm),
                  Text(fragment.title, style: AppTextStyles.cardTitle),
                  const SizedBox(height: 6),
                  Text(
                    fragment.description,
                    style: AppTextStyles.body,
                    maxLines: compact ? 2 : 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _meta(),
                  if (!compact) ...[
                    const SizedBox(height: AppSpacing.md),
                    _themes(),
                    const SizedBox(height: AppSpacing.md),
                    _reactions(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _image() {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: fragment.imageUrl!,
              fit: BoxFit.cover,
              placeholder: (_, _) => Container(color: AppColors.primarySoft),
              errorWidget: (_, _, _) => Container(
                color: AppColors.primarySoft,
                alignment: Alignment.center,
                child: const Icon(
                  CupertinoIcons.photo,
                  color: AppColors.primaryLight,
                ),
              ),
            ),
            if (fragment.rarity != FragmentRarity.common)
              Positioned(
                top: AppSpacing.md,
                right: AppSpacing.md,
                child: _rarityBadge(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _rarityBadge() {
    final (label, color) = switch (fragment.rarity) {
      FragmentRarity.uncommon => ('UNCOMMON', AppColors.success),
      FragmentRarity.rare => ('RARE', AppColors.accent),
      FragmentRarity.mythic => ('MYTHIC', AppColors.error),
      _ => ('COMMON', AppColors.textTertiary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: AppTextStyles.tag.copyWith(
          color: AppColors.surface,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        ClipOval(
          child: SizedBox(
            width: 28,
            height: 28,
            child: fragment.userAvatarUrl != null
                ? CachedNetworkImage(
                    imageUrl: fragment.userAvatarUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, _) =>
                        Container(color: AppColors.primarySoft),
                    errorWidget: (_, _, _) =>
                        Container(color: AppColors.primarySoft),
                  )
                : Container(
                    color: AppColors.primaryLight,
                    alignment: Alignment.center,
                    child: const Icon(
                      CupertinoIcons.person_fill,
                      color: AppColors.surface,
                      size: 16,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          fragment.userDisplayName,
          style: AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        Text(
          _typeLabel(fragment.type),
          style: AppTextStyles.caption.copyWith(color: AppColors.primary),
        ),
      ],
    );
  }

  String _typeLabel(FragmentType t) {
    switch (t) {
      case FragmentType.photo:
        return '照片碎片';
      case FragmentType.audio:
        return '聲音碎片';
      case FragmentType.text:
        return '文字碎片';
      case FragmentType.place:
        return '地點碎片';
    }
  }

  Widget _meta() {
    final df = DateFormat('M/d HH:mm');
    return Row(
      children: [
        const Icon(
          CupertinoIcons.location_solid,
          size: 12,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            '${fragment.district}${fragment.address != null ? ' · ${fragment.address}' : ''}',
            style: AppTextStyles.caption,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text('· ${df.format(fragment.createdAt)}',
            style: AppTextStyles.caption),
      ],
    );
  }

  Widget _themes() {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: fragment.themeIds.map((id) {
        final theme = MockThemes.byId(id);
        return AppChip(
          label: theme.name,
          icon: theme.icon,
          color: theme.color,
          tonal: true,
        );
      }).toList(),
    );
  }

  Widget _reactions() {
    if (fragment.reactions.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: fragment.reactions.entries.map((e) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Text(
            '${e.key} ${e.value}',
            style: AppTextStyles.tag,
          ),
        );
      }).toList(),
    );
  }
}
