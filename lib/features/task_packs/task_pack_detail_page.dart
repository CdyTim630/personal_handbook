import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_progress_bar.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../data/mock/mock_themes.dart';
import '../../domain/models/task_pack.dart';

class TaskPackDetailPage extends StatefulWidget {
  final TaskPack pack;
  const TaskPackDetailPage({super.key, required this.pack});

  @override
  State<TaskPackDetailPage> createState() => _TaskPackDetailPageState();
}

class _TaskPackDetailPageState extends State<TaskPackDetailPage> {
  bool _purchased = false;
  final Set<int> _completed = {};

  void _purchase() {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(widget.pack.name),
        message: Text('${widget.pack.price.display} · 一次付清，永久解鎖。'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _purchased = true);
            },
            child: const Text('確認購買（mock）'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop(),
          isDefaultAction: true,
          child: const Text('再想想'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pack = widget.pack;
    final unlocked = pack.isFree || _purchased;
    final progress =
        pack.tasks.isEmpty ? 0.0 : _completed.length / pack.tasks.length;

    return AppScaffold(
      bottomSafeArea: false,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppColors.background.withValues(alpha: 0.85),
        border: null,
        middle: Text(pack.name, style: AppTextStyles.sectionTitle),
        previousPageTitle: '任務包',
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xxxl,
        ),
        children: [
          _hero(pack, unlocked, progress),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('關於這個任務包', style: AppTextStyles.sectionTitle),
                const SizedBox(height: AppSpacing.sm),
                Text(pack.description, style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.md),
                ...pack.highlights.map(
                  (h) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          CupertinoIcons.checkmark_circle_fill,
                          size: 14,
                          color: pack.color,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(h, style: AppTextStyles.body),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '${pack.tasks.length} 個任務',
            style: AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: AppSpacing.md),
          ..._buildTaskList(pack, unlocked),
          if (!unlocked) ...[
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              text: '解鎖任務包 · ${pack.price.display}',
              icon: CupertinoIcons.lock_open,
              fullWidth: true,
              color: pack.color,
              onPressed: _purchase,
            ),
          ],
        ],
      ),
    );
  }

  Widget _hero(TaskPack pack, bool unlocked, double progress) {
    return AppCard(
      padding: EdgeInsets.zero,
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
                      pack.color,
                      pack.color.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(pack.icon,
                        color: AppColors.surface, size: 28),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    pack.tagline,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: AppColors.surface.withValues(alpha: 0.9),
                    ),
                  ),
                  Text(
                    pack.name,
                    style: AppTextStyles.heroTitle.copyWith(
                      color: AppColors.surface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (unlocked) ...[
                    Row(
                      children: [
                        Text(
                          '${_completed.length} / ${pack.tasks.length}',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.surface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '已完成',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.surface
                                .withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    AppProgressBar(
                      progress: progress,
                      color: AppColors.surface,
                      trackColor:
                          AppColors.surface.withValues(alpha: 0.25),
                      height: 6,
                    ),
                  ] else
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.22),
                        borderRadius:
                            BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(CupertinoIcons.lock_fill,
                              color: AppColors.surface, size: 12),
                          const SizedBox(width: 4),
                          Text(
                            pack.price.display,
                            style: AppTextStyles.tag.copyWith(
                              color: AppColors.surface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTaskList(TaskPack pack, bool unlocked) {
    final list = <Widget>[];
    for (var i = 0; i < pack.tasks.length; i++) {
      final t = pack.tasks[i];
      final done = _completed.contains(i);
      list.add(Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: unlocked
              ? () => setState(() {
                    if (done) {
                      _completed.remove(i);
                    } else {
                      _completed.add(i);
                    }
                  })
              : null,
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: done
                      ? pack.color
                      : (unlocked
                          ? AppColors.surfaceAlt
                          : AppColors.divider.withValues(alpha: 0.3)),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  unlocked
                      ? (done
                          ? CupertinoIcons.checkmark_alt
                          : CupertinoIcons.circle)
                      : CupertinoIcons.lock,
                  size: 16,
                  color: done
                      ? AppColors.surface
                      : (unlocked
                          ? AppColors.textSecondary
                          : AppColors.textTertiary),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.title,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: unlocked
                            ? AppColors.textPrimary
                            : AppColors.textTertiary,
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t.hint,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              if (unlocked && t.themeId != null) ...[
                const SizedBox(width: 6),
                AppChip(
                  label: MockThemes.byId(t.themeId!).name,
                  color: MockThemes.byId(t.themeId!).color,
                ),
              ],
            ],
          ),
        ),
      ));
    }
    return list;
  }
}
