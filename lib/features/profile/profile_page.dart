import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/warm_background.dart';
import '../../data/mock/mock_fragments.dart';
import '../../data/mock/mock_themes.dart';
import '../../data/mock/mock_user.dart';
import '../fragment_detail/fragment_detail_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = MockUser.me;
    final mine = MockFragments.mine();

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
                    0,
                  ),
                  child: Row(
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 60,
                          height: 60,
                          child: user.avatarUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: user.avatarUrl!,
                                  fit: BoxFit.cover,
                                  placeholder: (_, _) => Container(
                                      color: AppColors.primarySoft),
                                  errorWidget: (_, _, _) => Container(
                                      color: AppColors.primarySoft),
                                )
                              : Container(color: AppColors.primaryLight),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.displayName,
                                style: AppTextStyles.pageTitle),
                            const SizedBox(height: 2),
                            Text(
                              user.bio ?? '',
                              style: AppTextStyles.bodySoft,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        color: AppColors.surface,
                        onPressed: () {},
                        child: const Icon(
                          CupertinoIcons.settings,
                          color: AppColors.textPrimary,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    0,
                  ),
                  child: _PersonaCard(
                    persona: user.cityPersona,
                    favoriteThemes: user.favoriteThemeIds,
                    districts: user.mostExploredDistricts,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    0,
                  ),
                  child: _StatsRow(),
                ),
              ),
              const SliverToBoxAdapter(
                child: SectionHeader(
                  eyebrow: '我的收藏',
                  title: '${28} 個城市碎片',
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
                    childAspectRatio: 0.78,
                  ),
                  itemCount: mine.length,
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        CupertinoPageRoute(
                          builder: (_) =>
                              FragmentDetailPage(fragment: mine[i]),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (mine[i].imageUrl != null)
                            CachedNetworkImage(
                              imageUrl: mine[i].imageUrl!,
                              fit: BoxFit.cover,
                              placeholder: (_, _) => Container(
                                  color: AppColors.primarySoft),
                              errorWidget: (_, _, _) => Container(
                                  color: AppColors.primarySoft),
                            ),
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.transparent,
                                    AppColors.textPrimary
                                        .withValues(alpha: 0.55),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mine[i].title,
                                  style: AppTextStyles.cardTitle.copyWith(
                                    color: AppColors.surface,
                                    fontSize: 15,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  mine[i].district,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.surface
                                        .withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _PersonaCard extends StatelessWidget {
  final String persona;
  final List<String> favoriteThemes;
  final List<String> districts;

  const _PersonaCard({
    required this.persona,
    required this.favoriteThemes,
    required this.districts,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg + 2),
      color: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '本週人格',
            style: AppTextStyles.eyebrow.copyWith(
              color: AppColors.surface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(
                CupertinoIcons.compass,
                color: AppColors.surface,
                size: 28,
              ),
              const SizedBox(width: 10),
              Text(
                persona,
                style: AppTextStyles.heroTitle.copyWith(
                  color: AppColors.surface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '你最常停下來看的，是那些看起來沒什麼但藏著故事的角落。',
            style: AppTextStyles.bodySoft.copyWith(
              color: AppColors.surface.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...favoriteThemes.map((id) {
                final t = MockThemes.byId(id);
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(t.icon, color: AppColors.surface, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        t.name,
                        style: AppTextStyles.tag.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              ...districts.map((d) => AppChip(
                    label: d,
                    color: AppColors.surface,
                    tonal: true,
                  )),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = MockUser.me;
    return Row(
      children: [
        Expanded(child: _stat('${user.fragmentCount}', '碎片')),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: _stat('${user.streakDays}', '連續天數')),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: _stat('${user.badgeCount}', '徽章')),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _stat(
              '${user.unlockedDistricts}/${user.totalDistricts}', '行政區'),
        ),
      ],
    );
  }

  Widget _stat(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
            color: AppColors.divider.withValues(alpha: 0.6), width: 0.6),
      ),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.cardTitle),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
