import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../data/mock/mock_task_packs.dart';
import '../../domain/models/task_pack.dart';
import 'task_pack_detail_page.dart';

class TaskPackBrowsePage extends StatelessWidget {
  const TaskPackBrowsePage({super.key});

  @override
  Widget build(BuildContext context) {
    final packs = MockTaskPacks.all;
    final free = packs.where((p) => p.isFree).toList();
    final paid = packs.where((p) => !p.isFree).toList();

    return AppScaffold(
      bottomSafeArea: false,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppColors.background.withValues(alpha: 0.85),
        border: null,
        middle: Text('任務包', style: AppTextStyles.sectionTitle),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xxxl,
        ),
        children: [
          Text(
            '比每日任務更有探索動機，由我們/在地人/品牌策展。',
            style: AppTextStyles.bodySoft,
          ),
          const SizedBox(height: AppSpacing.xl),
          if (free.isNotEmpty) ...[
            Text('免費任務包', style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.md),
            ...free.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _TaskPackCard(pack: p),
                )),
            const SizedBox(height: AppSpacing.xl),
          ],
          if (paid.isNotEmpty) ...[
            Text('精選任務包', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 4),
            Text('在地策展，含限定徽章與分享卡。',
                style: AppTextStyles.caption),
            const SizedBox(height: AppSpacing.md),
            ...paid.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _TaskPackCard(pack: p),
                )),
          ],
        ],
      ),
    );
  }
}

class _TaskPackCard extends StatelessWidget {
  final TaskPack pack;
  const _TaskPackCard({required this.pack});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (_) => TaskPackDetailPage(pack: pack),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      pack.color.withValues(alpha: 0.20),
                      pack.color.withValues(alpha: 0.06),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: pack.color,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Icon(pack.icon,
                            color: AppColors.surface, size: 22),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(pack.name, style: AppTextStyles.cardTitle),
                            const SizedBox(height: 2),
                            Text(pack.tagline,
                                style: AppTextStyles.caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      _priceTag(),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      AppChip(
                        label: '${pack.tasks.length} 個任務',
                        icon: CupertinoIcons.flag,
                        color: pack.color,
                      ),
                      AppChip(
                        label: pack.estimatedDuration,
                        icon: CupertinoIcons.clock,
                        color: AppColors.textSecondary,
                      ),
                      if (pack.districtFocus != null)
                        AppChip(
                          label: pack.districtFocus!,
                          icon: CupertinoIcons.map_pin_ellipse,
                          color: AppColors.primary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _priceTag() {
    final isFree = pack.isFree;
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: 5),
      decoration: BoxDecoration(
        color: isFree
            ? AppColors.success.withValues(alpha: 0.18)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: isFree
            ? null
            : Border.all(color: AppColors.primary, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isFree) ...[
            const Icon(CupertinoIcons.lock_fill,
                size: 10, color: AppColors.primary),
            const SizedBox(width: 4),
          ],
          Text(
            pack.price.display,
            style: AppTextStyles.tag.copyWith(
              fontWeight: FontWeight.w700,
              color: isFree ? AppColors.success : AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
