import 'package:flutter/cupertino.dart';

import '../../core/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_progress_bar.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/city_fragment_card.dart';
import '../../core/widgets/city_illustration.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/city_fragment.dart';
import '../../domain/models/city_task.dart';
import '../../domain/models/city_theme.dart';
import '../../data/mock/mock_task_packs.dart';
import '../../domain/models/task_pack.dart';
import '../../domain/services/achievement_service.dart';
import '../create_fragment/create_fragment_page.dart';
import '../fragment_detail/fragment_detail_page.dart';
import '../task_packs/task_pack_browse_page.dart';
import '../task_packs/task_pack_detail_page.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  Future<_TodayData>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<_TodayData> _load() async {
    final s = context.services;
    final task = await s.tasks.todayTask();
    final user = await s.users.me();
    final feed = (await s.fragments.friendsFeed()).take(3).toList();
    final themes = (await s.themes.all()).take(6).toList();
    final snapshot = await s.achievements.snapshot();
    final persona = await s.achievements.persona();
    return _TodayData(
      task: task,
      user: user,
      friendFeed: feed,
      themes: themes,
      snapshot: snapshot,
      persona: persona,
    );
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 5) return '夜還很長';
    if (hour < 11) return '早安';
    if (hour < 14) return '午安';
    if (hour < 18) return '下午好';
    if (hour < 22) return '晚上好';
    return '今天辛苦了';
  }

  CityScene get _scene {
    final hour = DateTime.now().hour;
    if (hour < 6 || hour >= 22) return CityScene.nightStreet;
    if (hour < 11) return CityScene.morningSkyline;
    if (hour < 17) return CityScene.alley;
    return CityScene.riverside;
  }

  void _openCreate() {
    Navigator.of(context, rootNavigator: true)
        .push(CupertinoPageRoute(
      fullscreenDialog: true,
      builder: (_) => const CreateFragmentPage(),
    ))
        .then((_) {
      setState(() => _data = _load());
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bottomSafeArea: false,
      child: FutureBuilder<_TodayData>(
        future: _data,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CupertinoActivityIndicator());
          }
          final d = snap.data!;
          return CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(child: _hero(d)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: _TodayTaskCard(
                      task: d.task, themes: d.taskThemes, onStart: _openCreate),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: _ProgressCard(
                    snapshot: d.snapshot,
                    persona: d.persona,
                  ),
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
                  height: 148,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: d.themes.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.md),
                    itemBuilder: (_, i) =>
                        _ThemeBlockCard(theme: d.themes[i]),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SectionHeader(
                  eyebrow: '由人策展',
                  title: '任務包',
                  action: '看全部',
                  onAction: () {
                    Navigator.of(context).push(
                      CupertinoPageRoute(
                        builder: (_) => const TaskPackBrowsePage(),
                      ),
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 130,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: MockTaskPacks.all.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.md),
                    itemBuilder: (_, i) {
                      final pack = MockTaskPacks.all[i];
                      return _TaskPackTile(pack: pack);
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: CityFragmentCard(
                    fragment: d.friendFeed[i],
                    compact: true,
                    onTap: () => Navigator.of(context).push(
                      CupertinoPageRoute(
                        builder: (_) =>
                            FragmentDetailPage(fragment: d.friendFeed[i]),
                      ),
                    ),
                  ),
                ),
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemCount: d.friendFeed.length,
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

  Widget _hero(_TodayData d) {
    return Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: 0.55,
            child: CityIllustration(scene: _scene, height: 240),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.background.withValues(alpha: 0.0),
                  AppColors.background.withValues(alpha: 0.80),
                  AppColors.background,
                ],
                stops: const [0.0, 0.65, 1.0],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '城市碎片',
                style: AppTextStyles.eyebrow.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 6),
              Text('$_greeting，${d.user.displayName}',
                  style: AppTextStyles.heroTitle),
              const SizedBox(height: 6),
              Text('今天也來收集一點${d.user.city}吧。',
                  style: AppTextStyles.bodySoft),
              const SizedBox(height: AppSpacing.md),
              _StreakRow(streak: d.snapshot.streak),
            ],
          ),
        ),
      ],
    );
  }
}

class _TodayData {
  final CityTask task;
  final AppUser user;
  final List<CityFragment> friendFeed;
  final List<CityTheme> themes;
  final AchievementSnapshot snapshot;
  final CityPersona persona;

  _TodayData({
    required this.task,
    required this.user,
    required this.friendFeed,
    required this.themes,
    required this.snapshot,
    required this.persona,
  });

  List<CityTheme> get taskThemes =>
      themes.where((t) => task.themeIds.contains(t.id)).toList();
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
              const Icon(CupertinoIcons.flame_fill,
                  size: 14, color: AppColors.accent),
              const SizedBox(width: 6),
              Text('連續 $streak 天',
                  style:
                      AppTextStyles.tag.copyWith(color: AppColors.accent)),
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
  final List<CityTheme> themes;
  final VoidCallback onStart;

  const _TodayTaskCard({
    required this.task,
    required this.themes,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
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
                    AppColors.softCoral.withValues(alpha: 0.10),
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
                            fontWeight: FontWeight.w600),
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
                      onPressed: onStart,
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

class _ProgressCard extends StatelessWidget {
  final AchievementSnapshot snapshot;
  final CityPersona persona;
  const _ProgressCard({required this.snapshot, required this.persona});

  static const _totalDistricts = 12;

  @override
  Widget build(BuildContext context) {
    final unlocked = snapshot.districtProgress.length;
    final districtProgress = unlocked / _totalDistricts;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('你的台北', style: AppTextStyles.sectionTitle),
              const Spacer(),
              Text(
                '${snapshot.totalFragments} 片',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppProgressBar(
            progress: districtProgress,
            height: 8,
            gradient: const [AppColors.primary, AppColors.accent],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Flexible(
                child: Text(
                  '已涉足 $unlocked / $_totalDistricts 行政區',
                  style: AppTextStyles.caption,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  '本週人格 · ${persona.name}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeBlockCard extends StatelessWidget {
  final CityTheme theme;
  const _ThemeBlockCard({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
            color: theme.color.withValues(alpha: 0.20), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.color.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(theme.icon, size: 18, color: theme.color),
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
        ],
      ),
    );
  }
}

class _TaskPackTile extends StatelessWidget {
  final TaskPack pack;
  const _TaskPackTile({required this.pack});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (_) => TaskPackDetailPage(pack: pack),
        ),
      ),
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              pack.color.withValues(alpha: 0.18),
              pack.color.withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: pack.color.withValues(alpha: 0.20),
            width: 0.8,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: pack.color,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child:
                      Icon(pack.icon, color: AppColors.surface, size: 14),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: pack.isFree
                        ? AppColors.success.withValues(alpha: 0.18)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: pack.isFree
                        ? null
                        : Border.all(color: pack.color, width: 0.8),
                  ),
                  child: Text(
                    pack.price.display,
                    style: AppTextStyles.tag.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: pack.isFree ? AppColors.success : pack.color,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              pack.name,
              style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              pack.tagline,
              style: AppTextStyles.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
