import 'package:flutter/cupertino.dart';

import '../../core/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_privacy_badge.dart';
import '../../core/widgets/app_progress_bar.dart';
import '../../core/widgets/app_segmented_control.dart';
import '../../domain/models/city_fragment.dart';
import '../../domain/models/city_theme.dart';

class CreateFragmentPage extends StatefulWidget {
  /// When true, skips straight to step 0 with a hint that user can tap
  /// "快速儲存" once they have photo + one sentence.
  final bool quick;

  const CreateFragmentPage({super.key, this.quick = false});

  @override
  State<CreateFragmentPage> createState() => _CreateFragmentPageState();
}

class _CreateFragmentPageState extends State<CreateFragmentPage> {
  final _pageCtrl = PageController();
  int _step = 0;

  // form state
  FragmentType _type = FragmentType.photo;
  String? _imageUrl; // mock — would be local file path in real
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final Set<String> _themeIds = {};
  FragmentVisibility _visibility = FragmentVisibility.public;

  // auto-filled context
  final DateTime _now = DateTime.now();
  String get _autoDistrict => '中山區';
  String get _autoAddress => '中山區南京西路一段';
  String get _autoWeather => '多雲 23°C';
  String get _autoMetro => '中山站 4 號出口 · 200m';

  late Future<List<CityTheme>> _themesFuture;

  @override
  void initState() {
    super.initState();
    _themesFuture = _loadThemes();
  }

  Future<List<CityTheme>> _loadThemes() => context.services.themes.all();

  @override
  void dispose() {
    _pageCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  bool get _canQuickSave =>
      _imageUrl != null && _titleCtrl.text.trim().isNotEmpty;
  bool get _canPublish => _canQuickSave && _themeIds.isNotEmpty;

  void _next() {
    if (_step < 3) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    } else {
      _publish();
    }
  }

  void _prev() {
    if (_step > 0) {
      _pageCtrl.previousPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _publish({bool quick = false}) async {
    final themesList = _themeIds.isEmpty ? <String>['alley'] : _themeIds.toList();
    await context.services.fragments.create(
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty
          ? '一個來自$_autoAddress的瞬間。'
          : _descCtrl.text.trim(),
      type: _type,
      imageUrl: _imageUrl,
      address: _autoAddress,
      district: _autoDistrict,
      themeIds: themesList,
      visibility: quick ? FragmentVisibility.private : _visibility,
    );
    if (!mounted) return;
    await _showSuccessSheet(quick: quick);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _showSuccessSheet({required bool quick}) {
    return showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.lg + 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.checkmark_alt,
                  color: AppColors.success,
                  size: 28,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                quick ? '先存起來了' : '一個碎片，被你保存下來了',
                style: AppTextStyles.cardTitle,
              ),
              const SizedBox(height: 6),
              Text(
                quick
                    ? '這個碎片現在是私人的，等你有時間再補上主題與位置。'
                    : '+${10 + _themeIds.length * 5} EXP · 「巷弄觀察者」進度 +1',
                style: AppTextStyles.bodySoft,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                text: '完成',
                fullWidth: true,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _stepTitle => switch (_step) {
        0 => '加一張照片',
        1 => '一句話的故事',
        2 => '在哪裡，是什麼',
        3 => '誰能看到',
        _ => '',
      };

  String get _ctaLabel => switch (_step) {
        3 => '發布這個碎片',
        _ => '繼續',
      };

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppColors.background,
        border: null,
        middle: Text(_stepTitle, style: AppTextStyles.sectionTitle),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _prev,
          child: Text(_step == 0 ? '取消' : '上一步'),
        ),
        trailing: _step >= 1 && _canQuickSave
            ? CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => _publish(quick: true),
                child: Text(
                  '快速儲存',
                  style: AppTextStyles.button.copyWith(
                    color: AppColors.primary,
                    fontSize: 15,
                  ),
                ),
              )
            : null,
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: AppProgressBar(
                progress: (_step + 1) / 4,
                gradient: const [AppColors.primary, AppColors.accent],
                height: 4,
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _step = i),
                children: [
                  _buildStepPhoto(),
                  _buildStepStory(),
                  _buildStepContext(),
                  _buildStepPrivacy(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppButton(
                text: _ctaLabel,
                icon: _step == 3
                    ? CupertinoIcons.paperplane
                    : CupertinoIcons.arrow_right,
                fullWidth: true,
                onPressed: _validateStep() ? _next : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _validateStep() {
    return switch (_step) {
      0 => _imageUrl != null,
      1 => _titleCtrl.text.trim().isNotEmpty,
      2 => _themeIds.isNotEmpty,
      3 => _canPublish,
      _ => false,
    };
  }

  Widget _buildStepPhoto() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSegmentedControl<FragmentType>(
            selected: _type,
            onChanged: (t) => setState(() => _type = t),
            segments: const [
              AppSegment(
                  label: '照片', value: FragmentType.photo, icon: CupertinoIcons.camera),
              AppSegment(
                  label: '文字',
                  value: FragmentType.text,
                  icon: CupertinoIcons.text_alignleft),
              AppSegment(
                  label: '地點',
                  value: FragmentType.place,
                  icon: CupertinoIcons.map_pin_ellipse),
              AppSegment(
                  label: '聲音', value: FragmentType.audio, icon: CupertinoIcons.mic),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          GestureDetector(
            onTap: () {
              // mock photo selection
              setState(() {
                _imageUrl =
                    'https://images.unsplash.com/photo-1525441902635-72fd34a72253?w=900&q=80';
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 260,
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                image: _imageUrl != null
                    ? DecorationImage(
                        image: NetworkImage(_imageUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
                border: Border.all(
                  color: AppColors.primaryLight.withValues(
                      alpha: _imageUrl == null ? 0.4 : 0.0),
                  width: 1.2,
                ),
              ),
              child: _imageUrl != null
                  ? null
                  : Center(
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
                                  color: AppColors.textPrimary
                                      .withValues(alpha: 0.04),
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
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '城市碎片不是要你拍漂亮的照片，是要你拍一個你想記得的瞬間。',
            style: AppTextStyles.caption.copyWith(
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepStory() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('一句話描述這個瞬間', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.sm),
          CupertinoTextField(
            controller: _titleCtrl,
            placeholder: '例：雨天騎樓',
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
          Text('為什麼想留下它？（可以留空）',
              style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.sm),
          CupertinoTextField(
            controller: _descCtrl,
            placeholder: '可以是一個觀察、一個情緒、一個想對未來自己說的話。',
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
          const SizedBox(height: AppSpacing.md),
          Text(
            '寫不出來也沒關係，你可以之後再回來補。',
            style: AppTextStyles.caption.copyWith(fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContext() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('我們已經幫你補了這些', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            color: AppColors.surfaceAlt.withValues(alpha: 0.5),
            child: Column(
              children: [
                _autoRow(CupertinoIcons.location_solid, _autoAddress, '位置'),
                _autoDivider(),
                _autoRow(CupertinoIcons.tram_fill, _autoMetro, '附近捷運'),
                _autoDivider(),
                _autoRow(CupertinoIcons.cloud, _autoWeather, '天氣'),
                _autoDivider(),
                _autoRow(CupertinoIcons.time,
                    _formatTime(_now), '時間'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('選 1–3 個主題', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 4),
          Text('決定這個碎片會出現在哪些圖鑑裡。',
              style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.md),
          FutureBuilder<List<CityTheme>>(
            future: _themesFuture,
            builder: (_, snap) {
              if (!snap.hasData) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: CupertinoActivityIndicator(),
                );
              }
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: snap.data!.map((t) {
                  final selected = _themeIds.contains(t.id);
                  return AppChip(
                    label: t.name,
                    icon: t.icon,
                    color: t.color,
                    selected: selected,
                    tonal: false,
                    onTap: () {
                      setState(() {
                        if (selected) {
                          _themeIds.remove(t.id);
                        } else if (_themeIds.length < 3) {
                          _themeIds.add(t.id);
                        }
                      });
                    },
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStepPrivacy() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('誰能看到', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          ..._visibilityOptions(),
          const SizedBox(height: AppSpacing.xl),
          Text('別人會看到什麼', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 4),
          Text(
            '這是公開時的預覽，私人/朋友模式會隱藏精準位置。',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppSpacing.md),
          _previewCard(),
        ],
      ),
    );
  }

  List<Widget> _visibilityOptions() {
    final options = [
      (
        FragmentVisibility.public,
        '公開',
        '所有使用者都能看到精準位置。',
        CupertinoIcons.globe,
      ),
      (
        FragmentVisibility.friends,
        '朋友可見',
        '位置會模糊到行政區。',
        CupertinoIcons.person_2,
      ),
      (
        FragmentVisibility.private,
        '私人',
        '只進你的圖鑑，不出現在動態。',
        CupertinoIcons.lock,
      ),
    ];
    return options.map((o) {
      final selected = _visibility == o.$1;
      return GestureDetector(
        onTap: () => setState(() => _visibility = o.$1),
        behavior: HitTestBehavior.opaque,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.08)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : AppColors.divider.withValues(alpha: 0.6),
              width: selected ? 1.2 : 0.6,
            ),
          ),
          child: Row(
            children: [
              Icon(
                o.$4,
                color: selected ? AppColors.primary : AppColors.textSecondary,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.$2,
                        style: AppTextStyles.body
                            .copyWith(fontWeight: FontWeight.w600)),
                    Text(o.$3, style: AppTextStyles.caption),
                  ],
                ),
              ),
              if (selected)
                const Icon(
                  CupertinoIcons.checkmark_alt_circle_fill,
                  color: AppColors.primary,
                  size: 20,
                ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _previewCard() {
    final isPublic = _visibility == FragmentVisibility.public;
    final isFriends = _visibility == FragmentVisibility.friends;
    final isPrivate = _visibility == FragmentVisibility.private;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.person_fill,
                  color: AppColors.surface,
                  size: 16,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text('你', style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w500)),
              const Spacer(),
              AppPrivacyBadge(visibility: _visibility, compact: true),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            _titleCtrl.text.trim().isEmpty ? '（你的標題會出現在這裡）' : _titleCtrl.text,
            style: AppTextStyles.cardTitle,
          ),
          const SizedBox(height: 4),
          Text(
            isPrivate
                ? '私人碎片不會顯示在動態，只在你的圖鑑裡。'
                : (_descCtrl.text.trim().isEmpty
                    ? '（你的故事會出現在這裡）'
                    : _descCtrl.text),
            style: AppTextStyles.body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Icon(
                CupertinoIcons.location_solid,
                size: 12,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  isPublic
                      ? _autoAddress
                      : (isFriends ? _autoDistrict : '位置不公開'),
                  style: AppTextStyles.caption,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _autoRow(IconData icon, String value, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(value, style: AppTextStyles.body)),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }

  Widget _autoDivider() => Container(
        height: 0.5,
        color: AppColors.divider.withValues(alpha: 0.5),
      );

  String _formatTime(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '${t.month}/${t.day} $h:$m';
  }
}
