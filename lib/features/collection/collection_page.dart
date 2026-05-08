import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/warm_background.dart';
import '../../data/mock/mock_fragments.dart';
import '../../data/mock/mock_themes.dart';
import '../../data/mock/mock_user.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/city_theme.dart';
import 'theme_dex_page.dart';

class CollectionPage extends StatelessWidget {
  const CollectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = MockUser.me;

    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      child: WarmBackground(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('我的圖鑑', style: AppTextStyles.eyebrow),
                      const SizedBox(height: 6),
                      Text('${user.city}收集進度',
                          style: AppTextStyles.heroTitle),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: _StatsHero(),
                ),
              ),
              const SliverToBoxAdapter(
                child: SectionHeader(
                  eyebrow: '主題圖鑑',
                  title: '12 個分類，慢慢填滿',
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                sliver: SliverGrid.builder(
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                    childAspectRatio: 1.05,
                  ),
                  itemCount: MockThemes.all.length,
                  itemBuilder: (_, i) {
                    final theme = MockThemes.all[i];
                    final collected = MockFragments.byTheme(theme.id).length +
                        (i % 4); // mock variation
                    return _ThemeDexCard(
                      theme: theme,
                      collected: collected,
                      onTap: () {
                        Navigator.of(context).push(
                          CupertinoPageRoute(
                            builder: (_) => ThemeDexPage(theme: theme),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SliverToBoxAdapter(
                child: SectionHeader(
                  eyebrow: '徽章',
                  title: '你解鎖了 5 個',
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 110,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: MockUser.badges.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.md),
                    itemBuilder: (_, i) =>
                        _BadgeChip(badge: MockUser.badges[i]),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.xxxl + AppSpacing.xl),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = MockUser.me;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg + 2),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _stat(
                  '城市碎片',
                  '${user.fragmentCount}',
                  CupertinoIcons.square_grid_2x2_fill,
                  AppColors.primary,
                ),
              ),
              _divider(),
              Expanded(
                child: _stat(
                  '完成任務',
                  '${user.taskCompletedCount}',
                  CupertinoIcons.checkmark_seal_fill,
                  AppColors.accent,
                ),
              ),
              _divider(),
              Expanded(
                child: _stat(
                  '徽章',
                  '${user.badgeCount}',
                  CupertinoIcons.rosette,
                  AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: Container(
              height: 8,
              color: AppColors.surfaceAlt,
              child: LayoutBuilder(
                builder: (_, c) {
                  final progress =
                      user.unlockedDistricts / user.totalDistricts;
                  return Row(
                    children: [
                      Container(
                        width: c.maxWidth * progress,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.accent,
                            ],
                          ),
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '已解鎖 ${user.unlockedDistricts} / ${user.totalDistricts} 個行政區',
                style: AppTextStyles.caption,
              ),
              Text(
                '本週人格 · ${user.cityPersona}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(height: 8),
        Text(value, style: AppTextStyles.cardTitle),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 50,
        color: AppColors.divider.withValues(alpha: 0.5),
      );
}

class _ThemeDexCard extends StatelessWidget {
  final CityTheme theme;
  final int collected;
  final VoidCallback onTap;

  const _ThemeDexCard({
    required this.theme,
    required this.collected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (collected / theme.targetCount).clamp(0.0, 1.0);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md + 2),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: AppColors.divider.withValues(alpha: 0.6),
            width: 0.6,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.04),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(theme.icon, color: theme.color, size: 16),
                ),
                const Spacer(),
                Text(
                  '$collected / ${theme.targetCount}',
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.color,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(theme.name,
                style: AppTextStyles.cardTitle.copyWith(fontSize: 16)),
            const SizedBox(height: 2),
            Text(
              theme.description,
              style: AppTextStyles.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: Container(
                height: 4,
                color: AppColors.surfaceAlt,
                child: LayoutBuilder(
                  builder: (_, c) => Row(
                    children: [
                      Container(
                        width: c.maxWidth * progress,
                        color: theme.color,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final AppBadge badge;
  const _BadgeChip({required this.badge});

  IconData get _icon => switch (badge.iconName) {
        'sparkles' => CupertinoIcons.sparkles,
        'cloud_rain' => CupertinoIcons.cloud_rain,
        'tag' => CupertinoIcons.tag_fill,
        'moon_stars' => CupertinoIcons.moon_stars_fill,
        'drop' => CupertinoIcons.drop_fill,
        'map' => CupertinoIcons.map_fill,
        'bag' => CupertinoIcons.bag_fill,
        'tram_fill' => CupertinoIcons.tram_fill,
        _ => CupertinoIcons.rosette,
      };

  @override
  Widget build(BuildContext context) {
    final color = badge.earned ? AppColors.accent : AppColors.textTertiary;
    return Container(
      width: 100,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColors.divider.withValues(alpha: 0.6),
          width: 0.6,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: badge.earned
                  ? color.withValues(alpha: 0.18)
                  : AppColors.surfaceAlt,
              shape: BoxShape.circle,
            ),
            child: Icon(_icon,
                color: badge.earned ? color : AppColors.textTertiary,
                size: 20),
          ),
          const SizedBox(height: 6),
          Text(
            badge.name,
            style: AppTextStyles.tag.copyWith(
              fontWeight: FontWeight.w600,
              color: badge.earned ? AppColors.textPrimary : AppColors.textTertiary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
