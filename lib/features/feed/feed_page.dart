import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/city_fragment_card.dart';
import '../../core/widgets/warm_background.dart';
import '../../data/mock/mock_fragments.dart';
import '../fragment_detail/fragment_detail_page.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  int _filter = 0;

  static const _filters = ['朋友', '同城', '今日任務', '精選'];

  @override
  Widget build(BuildContext context) {
    final fragments = MockFragments.friendsFeed();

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
                      Text('動態', style: AppTextStyles.eyebrow),
                      const SizedBox(height: 6),
                      Text(
                        '城市裡有人在動',
                        style: AppTextStyles.heroTitle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '今天 ${fragments.length} 個人收集了一些東西。',
                        style: AppTextStyles.bodySoft,
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => AppChip(
                      label: _filters[i],
                      selected: _filter == i,
                      onTap: () => setState(() => _filter = i),
                      tonal: false,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  0,
                ),
                sliver: SliverList.separated(
                  itemBuilder: (_, i) {
                    final f = fragments[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CityFragmentCard(
                          fragment: f,
                          onTap: () {
                            Navigator.of(context).push(
                              CupertinoPageRoute(
                                builder: (_) =>
                                    FragmentDetailPage(fragment: f),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const _ReactionRow(),
                      ],
                    );
                  },
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.xl),
                  itemCount: fragments.length,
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

class _ReactionRow extends StatelessWidget {
  const _ReactionRow();

  static const _reactions = [
    '我懂',
    '想去',
    '太台北',
    '好溫柔',
    '下次帶我',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _reactions
            .map(
              (r) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: AppChip(
                  label: r,
                  tonal: false,
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
