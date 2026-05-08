import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_chip.dart';
import '../../data/mock/mock_themes.dart';
import '../../domain/models/city_fragment.dart';

class CreateFragmentPage extends StatefulWidget {
  const CreateFragmentPage({super.key});

  @override
  State<CreateFragmentPage> createState() => _CreateFragmentPageState();
}

class _CreateFragmentPageState extends State<CreateFragmentPage> {
  FragmentType _type = FragmentType.photo;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final Set<String> _selectedThemes = {};
  FragmentVisibility _visibility = FragmentVisibility.public;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  bool get _canPublish =>
      _titleCtrl.text.trim().isNotEmpty &&
      _descCtrl.text.trim().isNotEmpty &&
      _selectedThemes.isNotEmpty;

  void _publish() {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('發布成功'),
        content: const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('一個城市碎片，被你保存下來了。'),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('好'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppColors.background,
        border: null,
        middle: Text('新增碎片', style: AppTextStyles.sectionTitle),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        trailing: GestureDetector(
          onTap: _canPublish ? _publish : null,
          child: Text(
            '發布',
            style: AppTextStyles.button.copyWith(
              color: _canPublish ? AppColors.primary : AppColors.textTertiary,
              fontSize: 15,
            ),
          ),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxxl,
          ),
          children: [
            _typeSelector(),
            const SizedBox(height: AppSpacing.xl),
            _photoArea(),
            const SizedBox(height: AppSpacing.xl),
            Text('標題', style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            CupertinoTextField(
              controller: _titleCtrl,
              placeholder: '一句話描述這個畫面',
              padding: const EdgeInsets.all(AppSpacing.md),
              style: AppTextStyles.body,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                    color: AppColors.divider.withValues(alpha: 0.6),
                    width: 0.6),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('故事', style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            CupertinoTextField(
              controller: _descCtrl,
              placeholder: '為什麼這個畫面值得被收藏？',
              padding: const EdgeInsets.all(AppSpacing.md),
              maxLines: 5,
              style: AppTextStyles.body,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                    color: AppColors.divider.withValues(alpha: 0.6),
                    width: 0.6),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.xl),
            _location(),
            const SizedBox(height: AppSpacing.xl),
            Text('主題', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 4),
            Text(
              '至少選一個，最多三個',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MockThemes.all.map((t) {
                final selected = _selectedThemes.contains(t.id);
                return AppChip(
                  label: t.name,
                  icon: t.icon,
                  color: t.color,
                  selected: selected,
                  tonal: false,
                  onTap: () {
                    setState(() {
                      if (selected) {
                        _selectedThemes.remove(t.id);
                      } else if (_selectedThemes.length < 3) {
                        _selectedThemes.add(t.id);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('誰能看到', style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.md),
            _visibilityPicker(),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              text: '發布這個碎片',
              icon: CupertinoIcons.paperplane,
              fullWidth: true,
              onPressed: _canPublish ? _publish : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeSelector() {
    final types = [
      (FragmentType.photo, '照片', CupertinoIcons.camera),
      (FragmentType.text, '文字', CupertinoIcons.text_alignleft),
      (FragmentType.place, '地點', CupertinoIcons.map_pin_ellipse),
      (FragmentType.audio, '聲音', CupertinoIcons.mic),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: types.map((t) {
          final selected = _type == t.$1;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _type = t.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? AppColors.surface : null,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: AppColors.textPrimary
                                .withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  children: [
                    Icon(
                      t.$3,
                      size: 18,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.$2,
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: selected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _photoArea() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: AppColors.primaryLight.withValues(alpha: 0.4),
          width: 1.2,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                CupertinoIcons.camera,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('點一下拍一張', style: AppTextStyles.cardTitle),
            const SizedBox(height: 4),
            Text(
              '相機 · 相簿 · 從歷史照片中挑',
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }

  Widget _location() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
            color: AppColors.divider.withValues(alpha: 0.6), width: 0.6),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(
              CupertinoIcons.location_solid,
              color: AppColors.primary,
              size: 16,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('中山區南京西路', style: AppTextStyles.body),
                Text('25.0524, 121.5210',
                    style: AppTextStyles.caption),
              ],
            ),
          ),
          const Icon(
            CupertinoIcons.chevron_right,
            color: AppColors.textTertiary,
            size: 14,
          ),
        ],
      ),
    );
  }

  Widget _visibilityPicker() {
    final options = [
      (
        FragmentVisibility.public,
        '公開',
        '所有使用者都能看到',
        CupertinoIcons.globe,
      ),
      (
        FragmentVisibility.friends,
        '朋友可見',
        '位置會模糊到行政區',
        CupertinoIcons.person_2,
      ),
      (
        FragmentVisibility.private,
        '私人',
        '只有你自己會看到',
        CupertinoIcons.lock,
      ),
    ];

    return Column(
      children: options
          .map(
            (o) => GestureDetector(
              onTap: () => setState(() => _visibility = o.$1),
              behavior: HitTestBehavior.opaque,
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: _visibility == o.$1
                      ? AppColors.primary.withValues(alpha: 0.08)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: _visibility == o.$1
                        ? AppColors.primary
                        : AppColors.divider.withValues(alpha: 0.6),
                    width: _visibility == o.$1 ? 1.2 : 0.6,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(o.$4,
                        color: _visibility == o.$1
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: 18),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(o.$2,
                              style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w600)),
                          Text(o.$3, style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    if (_visibility == o.$1)
                      const Icon(
                        CupertinoIcons.checkmark_alt_circle_fill,
                        color: AppColors.primary,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
