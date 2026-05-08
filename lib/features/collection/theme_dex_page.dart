import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_card.dart';
import '../../data/mock/mock_fragments.dart';
import '../../domain/models/city_fragment.dart';
import '../../domain/models/city_theme.dart';
import '../fragment_detail/fragment_detail_page.dart';

class ThemeDexPage extends StatelessWidget {
  final CityTheme theme;
  const ThemeDexPage({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    final fragments = MockFragments.byTheme(theme.id);
    final progress = (fragments.length / theme.targetCount).clamp(0.0, 1.0);

    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppColors.background.withValues(alpha: 0.85),
        border: null,
        middle: Text(theme.name, style: AppTextStyles.sectionTitle),
        previousPageTitle: '收藏',
      ),
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xxxl,
          ),
          children: [
            _Hero(theme: theme, progress: progress, count: fragments.length),
            const SizedBox(height: AppSpacing.xl),
            Text('已收藏 ${fragments.length} 個',
                style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.md),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 1,
              ),
              itemCount: theme.targetCount,
              itemBuilder: (_, i) {
                if (i < fragments.length) {
                  return _DexThumb(
                    fragment: fragments[i],
                    onTap: () {
                      Navigator.of(context).push(
                        CupertinoPageRoute(
                          builder: (_) =>
                              FragmentDetailPage(fragment: fragments[i]),
                        ),
                      );
                    },
                  );
                }
                return _DexLocked(color: theme.color);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final CityTheme theme;
  final double progress;
  final int count;
  const _Hero(
      {required this.theme, required this.progress, required this.count});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg + 2),
      color: theme.color.withValues(alpha: 0.06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: theme.color,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(theme.icon, color: AppColors.surface, size: 26),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(theme.name, style: AppTextStyles.pageTitle),
                    const SizedBox(height: 2),
                    Text(theme.description, style: AppTextStyles.bodySoft),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Text(
                '$count',
                style: AppTextStyles.heroTitle.copyWith(color: theme.color),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  '/ ${theme.targetCount}',
                  style: AppTextStyles.bodySoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: Container(
              height: 6,
              color: AppColors.surface,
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
    );
  }
}

class _DexThumb extends StatelessWidget {
  final CityFragment fragment;
  final VoidCallback onTap;
  const _DexThumb({required this.fragment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (fragment.imageUrl != null)
              CachedNetworkImage(
                imageUrl: fragment.imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, _) =>
                    Container(color: AppColors.primarySoft),
                errorWidget: (_, _, _) =>
                    Container(color: AppColors.primarySoft),
              )
            else
              Container(color: AppColors.primarySoft),
            Positioned(
              left: 6,
              bottom: 6,
              right: 6,
              child: Text(
                fragment.title,
                style: AppTextStyles.tag.copyWith(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w600,
                  shadows: const [
                    Shadow(
                      blurRadius: 6,
                      color: Color(0x99000000),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DexLocked extends StatelessWidget {
  final Color color;
  const _DexLocked({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.divider,
          width: 0.6,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Center(
        child: Icon(
          CupertinoIcons.lock,
          color: AppColors.textTertiary.withValues(alpha: 0.5),
          size: 20,
        ),
      ),
    );
  }
}
