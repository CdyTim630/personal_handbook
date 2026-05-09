import 'package:flutter/cupertino.dart';

import '../../core/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_progress_bar.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_segmented_control.dart';
import '../../core/widgets/section_header.dart';
import '../../data/repositories/mock_user_repository.dart' show allTaipeiDistrictNames;
import '../../domain/models/app_user.dart';
import '../../domain/models/city_fragment.dart';
import '../../domain/models/city_theme.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/services/achievement_service.dart';
import 'search_page.dart';
import 'theme_dex_page.dart';

enum _DexMode { theme, district, time }

class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key});

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  _DexMode _mode = _DexMode.theme;
  Future<_CollectionData>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Widget _searchButton() {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(0, 0),
      onPressed: () => Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (_) => const CollectionSearchPage(),
        ),
      ),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.divider.withValues(alpha: 0.6),
            width: 0.6,
          ),
        ),
        child: const Icon(
          CupertinoIcons.search,
          color: AppColors.textPrimary,
          size: 18,
        ),
      ),
    );
  }

  Future<_CollectionData> _load() async {
    final s = context.services;
    final user = await s.users.me();
    final badges = await s.users.myBadges();
    final districts =
        await s.achievements.districts(allDistrictNames: allTaipeiDistrictNames);
    final themes = await s.themes.all();
    final allFragments = await s.fragments.mine();
    final snapshot = await s.achievements.snapshot();
    return _CollectionData(
      user: user,
      badges: badges,
      districts: districts,
      themes: themes,
      myFragments: allFragments,
      snapshot: snapshot,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bottomSafeArea: false,
      child: FutureBuilder<_CollectionData>(
        future: _data,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CupertinoActivityIndicator());
          }
          final d = snap.data!;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('我的圖鑑', style: AppTextStyles.eyebrow),
                            const SizedBox(height: 6),
                            Text('${d.user.city}收集進度',
                                style: AppTextStyles.heroTitle),
                          ],
                        ),
                      ),
                      _searchButton(),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: _StatsHero(
                      snapshot: d.snapshot, persona: d.user.cityPersona),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.lg,
                    0,
                  ),
                  child: AppSegmentedControl<_DexMode>(
                    selected: _mode,
                    onChanged: (m) => setState(() => _mode = m),
                    segments: const [
                      AppSegment(
                        label: '主題',
                        value: _DexMode.theme,
                        icon: CupertinoIcons.tag,
                      ),
                      AppSegment(
                        label: '行政區',
                        value: _DexMode.district,
                        icon: CupertinoIcons.map,
                      ),
                      AppSegment(
                        label: '時間段',
                        value: _DexMode.time,
                        icon: CupertinoIcons.clock,
                      ),
                    ],
                  ),
                ),
              ),
              ..._buildModeSlivers(d),
              SliverToBoxAdapter(
                child: SectionHeader(
                  eyebrow: '徽章',
                  title:
                      '你解鎖了 ${d.snapshot.earnedBadgeCount} / ${d.snapshot.totalBadgeCount}',
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 132,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: d.snapshot.behaviorBadges.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.md),
                    itemBuilder: (_, i) => _BehaviorBadgeChip(
                        badge: d.snapshot.behaviorBadges[i]),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.xxxl + AppSpacing.xl),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildModeSlivers(_CollectionData d) {
    switch (_mode) {
      case _DexMode.theme:
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              0,
            ),
            sliver: SliverGrid.builder(
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.05,
              ),
              itemCount: d.themes.length,
              itemBuilder: (_, i) {
                final theme = d.themes[i];
                final collected = d.myFragments
                        .where((f) => f.themeIds.contains(theme.id))
                        .length +
                    (i % 4);
                return _ThemeDexCard(
                  theme: theme,
                  collected: collected,
                  onTap: () => Navigator.of(context).push(
                    CupertinoPageRoute(
                      builder: (_) => ThemeDexPage(theme: theme),
                    ),
                  ),
                );
              },
            ),
          ),
        ];
      case _DexMode.district:
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              0,
            ),
            sliver: SliverList.separated(
              itemBuilder: (_, i) => _DistrictRow(progress: d.districts.all[i]),
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemCount: d.districts.all.length,
            ),
          ),
        ];
      case _DexMode.time:
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              0,
            ),
            sliver: SliverGrid.builder(
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.4,
              ),
              itemCount: 4,
              itemBuilder: (_, i) {
                final mock = const [
                  ('清晨', '5–9', CupertinoIcons.sun_haze, AppColors.warning, 0.32),
                  ('白日', '10–17', CupertinoIcons.sun_min,
                      AppColors.marketYellow, 0.55),
                  ('黃昏', '17–19', CupertinoIcons.moon_circle,
                      AppColors.sunsetOrange, 0.42),
                  ('深夜', '22–4', CupertinoIcons.moon_stars,
                      AppColors.nightInk, 0.24),
                ];
                final m = mock[i];
                return _TimeBucketCard(
                  label: m.$1,
                  range: m.$2,
                  icon: m.$3,
                  color: m.$4,
                  ratio: m.$5,
                );
              },
            ),
          ),
        ];
    }
  }
}

class _CollectionData {
  final AppUser user;
  final List<AppBadge> badges;
  final DistrictExploration districts;
  final List<CityTheme> themes;
  final List<CityFragment> myFragments;
  final AchievementSnapshot snapshot;

  _CollectionData({
    required this.user,
    required this.badges,
    required this.districts,
    required this.themes,
    required this.myFragments,
    required this.snapshot,
  });
}

class _StatsHero extends StatelessWidget {
  final AchievementSnapshot snapshot;
  final String persona;
  const _StatsHero({required this.snapshot, required this.persona});

  static const _totalDistricts = 12;

  @override
  Widget build(BuildContext context) {
    final unlocked = snapshot.districtProgress.length;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg + 2),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _stat('城市碎片', '${snapshot.totalFragments}',
                    CupertinoIcons.square_grid_2x2_fill, AppColors.primary),
              ),
              _divider(),
              Expanded(
                child: _stat('完成任務', '${snapshot.tasksCompleted}',
                    CupertinoIcons.checkmark_seal_fill, AppColors.accent),
              ),
              _divider(),
              Expanded(
                child: _stat(
                  '徽章',
                  '${snapshot.earnedBadgeCount}/${snapshot.totalBadgeCount}',
                  CupertinoIcons.rosette,
                  AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppProgressBar(
            progress: unlocked / _totalDistricts,
            height: 8,
            gradient: const [AppColors.primary, AppColors.accent],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '已涉足 $unlocked / $_totalDistricts 個行政區',
                  style: AppTextStyles.caption,
                ),
              ),
              Flexible(
                child: Text(
                  '本週人格 · $persona',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
            AppProgressBar(progress: progress, color: theme.color, height: 4),
          ],
        ),
      ),
    );
  }
}

class _DistrictRow extends StatelessWidget {
  final DistrictProgress progress;
  const _DistrictRow({required this.progress});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: progress.unlocked
                  ? AppColors.primary.withValues(alpha: 0.14)
                  : AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              progress.unlocked
                  ? CupertinoIcons.map_pin_ellipse
                  : CupertinoIcons.lock,
              color: progress.unlocked
                  ? AppColors.primary
                  : AppColors.textTertiary,
              size: 18,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(progress.name,
                        style: AppTextStyles.cardTitle
                            .copyWith(fontSize: 16)),
                    const SizedBox(width: AppSpacing.sm),
                    if (!progress.unlocked)
                      Text(
                        '未解鎖',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                AppProgressBar(
                  progress: progress.exploredRatio,
                  height: 4,
                  color: progress.unlocked
                      ? AppColors.primary
                      : AppColors.divider,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            '${progress.fragmentCount} 片',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: progress.unlocked
                  ? AppColors.primary
                  : AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeBucketCard extends StatelessWidget {
  final String label;
  final String range;
  final IconData icon;
  final Color color;
  final double ratio;

  const _TimeBucketCard({
    required this.label,
    required this.range,
    required this.icon,
    required this.color,
    required this.ratio,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
            color: color.withValues(alpha: 0.20), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const Spacer(),
          Text(label,
              style: AppTextStyles.cardTitle.copyWith(fontSize: 16)),
          Text('$range 點 · ${(ratio * 100).round()}% 探索',
              style: AppTextStyles.caption),
          const SizedBox(height: 6),
          AppProgressBar(progress: ratio, color: color, height: 3),
        ],
      ),
    );
  }
}

class _BehaviorBadgeChip extends StatelessWidget {
  final BehaviorBadge badge;
  const _BehaviorBadgeChip({required this.badge});

  IconData get _icon => switch (badge.icon) {
        'sparkles' => CupertinoIcons.sparkles,
        'cloud_rain' => CupertinoIcons.cloud_rain,
        'tag' => CupertinoIcons.tag_fill,
        'moon_stars' => CupertinoIcons.moon_stars_fill,
        'drop' => CupertinoIcons.drop_fill,
        'map' => CupertinoIcons.map_fill,
        'bag' => CupertinoIcons.bag_fill,
        'tram_fill' => CupertinoIcons.tram_fill,
        'flag' => CupertinoIcons.flag_fill,
        'flame' => CupertinoIcons.flame_fill,
        _ => CupertinoIcons.rosette,
      };

  @override
  Widget build(BuildContext context) {
    final color = badge.earned ? AppColors.accent : AppColors.textTertiary;
    return Container(
      width: 110,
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
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: badge.earned
                  ? color.withValues(alpha: 0.18)
                  : AppColors.surfaceAlt,
              shape: BoxShape.circle,
            ),
            child: Icon(_icon,
                color: badge.earned ? color : AppColors.textTertiary,
                size: 18),
          ),
          const SizedBox(height: 6),
          Text(
            badge.name,
            style: AppTextStyles.tag.copyWith(
              fontWeight: FontWeight.w600,
              color: badge.earned
                  ? AppColors.textPrimary
                  : AppColors.textTertiary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          AppProgressBar(
            progress: badge.displayProgress,
            color: badge.earned ? AppColors.accent : AppColors.primaryLight,
            height: 3,
          ),
        ],
      ),
    );
  }
}
