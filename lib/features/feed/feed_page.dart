import 'package:flutter/cupertino.dart';

import '../../core/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_segmented_control.dart';
import '../../core/widgets/city_fragment_card.dart';
import '../../domain/models/city_fragment.dart';
import '../fragment_detail/fragment_detail_page.dart';

enum _FeedFilter { friends, sameCity, todayTask, curated }

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  _FeedFilter _filter = _FeedFilter.friends;
  Future<List<CityFragment>>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<List<CityFragment>> _load() =>
      context.services.fragments.friendsFeed();

  List<CityFragment> _applyFilter(List<CityFragment> all) {
    switch (_filter) {
      case _FeedFilter.friends:
        return all;
      case _FeedFilter.sameCity:
        return all
            .where((f) => f.district != '')
            .toList(); // mock — same city
      case _FeedFilter.todayTask:
        return all.where((f) => f.taskId != null).toList();
      case _FeedFilter.curated:
        return all.where((f) => f.rarity.index >= 2).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bottomSafeArea: false,
      child: FutureBuilder<List<CityFragment>>(
        future: _data,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CupertinoActivityIndicator());
          }
          final all = snap.data ?? const <CityFragment>[];
          final filtered = _applyFilter(all);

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('動態', style: AppTextStyles.eyebrow),
                      const SizedBox(height: 6),
                      Text(
                        '城市裡有人在動',
                        style: AppTextStyles.heroTitle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '今天 ${all.length} 個人收集了一些東西。',
                        style: AppTextStyles.bodySoft,
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: AppSegmentedControl<_FeedFilter>(
                    selected: _filter,
                    onChanged: (v) => setState(() => _filter = v),
                    segments: const [
                      AppSegment(
                          label: '朋友',
                          value: _FeedFilter.friends,
                          icon: CupertinoIcons.person_2),
                      AppSegment(
                          label: '同城',
                          value: _FeedFilter.sameCity,
                          icon: CupertinoIcons.building_2_fill),
                      AppSegment(
                          label: '今日任務',
                          value: _FeedFilter.todayTask,
                          icon: CupertinoIcons.flag),
                      AppSegment(
                          label: '精選',
                          value: _FeedFilter.curated,
                          icon: CupertinoIcons.sparkles),
                    ],
                  ),
                ),
              ),
              if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppEmptyState(
                    icon: CupertinoIcons.tray,
                    title: '這個分類今天還很安靜',
                    body: '試試別的分類，或自己也去收集一個。',
                    actionLabel: '回到朋友動態',
                    onAction: () =>
                        setState(() => _filter = _FeedFilter.friends),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  sliver: SliverList.separated(
                    itemBuilder: (_, i) {
                      final f = filtered[i];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CityFragmentCard(
                            fragment: f,
                            onTap: () => Navigator.of(context).push(
                              CupertinoPageRoute(
                                builder: (_) =>
                                    FragmentDetailPage(fragment: f),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _ReactionRow(),
                          const SizedBox(height: AppSpacing.sm),
                          _ActionRow(fragment: f),
                        ],
                      );
                    },
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.xl),
                    itemCount: filtered.length,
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
}

class _ReactionRow extends StatelessWidget {
  static const _reactions = ['我懂', '想去', '太台北', '好溫柔', '下次帶我'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _reactions
            .map(
              (r) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: AppChip(label: r, tonal: false),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final CityFragment fragment;
  const _ActionRow({required this.fragment});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      color: AppColors.surfaceAlt.withValues(alpha: 0.6),
      child: Row(
        children: [
          _miniAction(
              CupertinoIcons.bookmark, '想去這裡', AppColors.success),
          const SizedBox(width: AppSpacing.md),
          if (fragment.taskId != null)
            _miniAction(
                CupertinoIcons.flag_fill, '我也做這個任務', AppColors.primary)
          else
            _miniAction(
                CupertinoIcons.heart, '收藏靈感', AppColors.accent),
          const Spacer(),
          const Icon(
            CupertinoIcons.chevron_right,
            size: 12,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }

  Widget _miniAction(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.tag.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
