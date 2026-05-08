import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/city_fragment_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/warm_background.dart';
import '../../data/mock/mock_fragments.dart';
import '../../data/mock/mock_tasks.dart';
import '../../data/mock/mock_themes.dart';
import '../../data/mock/mock_user.dart';
import '../../domain/models/city_task.dart';
import '../fragment_detail/fragment_detail_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 5) return '夜還很長';
    if (hour < 11) return '早安';
    if (hour < 14) return '午安';
    if (hour < 18) return '下午好';
    if (hour < 22) return '晚上好';
    return '今天辛苦了';
  }

  @override
  Widget build(BuildContext context) {
    final task = MockTasks.todayTask();
    final user = MockUser.me;
    final friendFeed = MockFragments.friendsFeed().take(3).toList();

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
                      Text(
                        '城市碎片',
                        style: AppTextStyles.eyebrow.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$_greeting，${user.displayName}',
                        style: AppTextStyles.heroTitle,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '今天也來收集一點${user.city}吧。',
                        style: AppTextStyles.bodySoft,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _StreakRow(streak: user.streakDays),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: _TodayTaskCard(task: task),
                ),
              ),
              const SliverToBoxAdapter(
                child: SectionHeader(
                  eyebrow: '附近可以收集',
                  title: '今天適合的主題',
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 140,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: 6,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.md),
                    itemBuilder: (_, i) {
                      final theme = MockThemes.all[i];
                      return _ThemeBlockCard(
                        name: theme.name,
                        description: theme.description,
                        icon: theme.icon,
                        color: theme.color,
                      );
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SectionHeader(
                  eyebrow: '朋友剛剛收集了',
                  title: '城市裡有人在動',
                  action: '看更多',
                  onAction: () {},
                ),
              ),
              SliverList.separated(
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: CityFragmentCard(
                    fragment: friendFeed[i],
                    compact: true,
                    onTap: () {
                      Navigator.of(context).push(
                        CupertinoPageRoute(
                          builder: (_) =>
                              FragmentDetailPage(fragment: friendFeed[i]),
                        ),
                      );
                    },
                  ),
                ),
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemCount: friendFeed.length,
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

class _StreakRow extends StatelessWidget {
  final int streak;
  const _StreakRow({required this.streak});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                CupertinoIcons.flame_fill,
                size: 14,
                color: AppColors.accent,
              ),
              const SizedBox(width: 6),
              Text(
                '連續 $streak 天',
                style: AppTextStyles.tag.copyWith(color: AppColors.accent),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            '再記錄 1 個就解鎖「探索熱情」徽章',
            style: AppTextStyles.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _TodayTaskCard extends StatelessWidget {
  final CityTask task;
  const _TodayTaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final themes = task.themeIds.map(MockThemes.byId).toList();

    return AppCard(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.xl),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.06),
                    AppColors.accent.withValues(alpha: 0.10),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '今日任務',
                        style: AppTextStyles.tag.copyWith(
                          color: AppColors.surface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: List.generate(
                        3,
                        (i) => Padding(
                          padding: const EdgeInsets.only(left: 2),
                          child: Icon(
                            CupertinoIcons.star_fill,
                            size: 12,
                            color: i < task.difficulty
                                ? AppColors.accent
                                : AppColors.divider,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(task.title, style: AppTextStyles.pageTitle),
                const SizedBox(height: AppSpacing.sm),
                Text(task.description, style: AppTextStyles.bodySoft),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: themes
                      .map((t) => AppChip(
                            label: t.name,
                            icon: t.icon,
                            color: t.color,
                          ))
                      .toList(),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    _miniMeta(
                        CupertinoIcons.time, '${task.estimatedMinutes} 分'),
                    const SizedBox(width: AppSpacing.md),
                    _miniMeta(CupertinoIcons.gift, '+${task.rewardExp} EXP'),
                    const Spacer(),
                    AppButton(
                      text: '開始收集',
                      icon: CupertinoIcons.camera,
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniMeta(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

class _ThemeBlockCard extends StatelessWidget {
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  const _ThemeBlockCard({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.18), width: 0.8),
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
          Text(
            name,
            style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 2),
          Text(
            description,
            style: AppTextStyles.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
