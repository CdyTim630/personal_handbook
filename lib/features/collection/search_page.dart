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
import '../../data/repositories/mock_user_repository.dart'
    show allTaipeiDistrictNames;
import '../../domain/models/city_fragment.dart';
import '../../domain/models/city_theme.dart';
import '../../domain/services/achievement_service.dart';
import '../fragment_detail/fragment_detail_page.dart';

enum _Mode { search, inbox }

class CollectionSearchPage extends StatefulWidget {
  /// When true, opens directly into the inbox tab.
  final bool initialInbox;

  const CollectionSearchPage({super.key, this.initialInbox = false});

  @override
  State<CollectionSearchPage> createState() => _CollectionSearchPageState();
}

class _CollectionSearchPageState extends State<CollectionSearchPage> {
  late _Mode _mode = widget.initialInbox ? _Mode.inbox : _Mode.search;
  Future<_SearchData>? _data;

  final _queryCtrl = TextEditingController();
  final Set<String> _selectedThemes = {};
  final Set<String> _selectedDistricts = {};
  TimeOfDayBucket? _timeBucket;
  FragmentVisibility? _visibility;

  @override
  void initState() {
    super.initState();
    _queryCtrl.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<_SearchData> _load() async {
    final s = context.services;
    final mine = await s.fragments.mine();
    final themes = await s.themes.all();
    final inbox = await s.achievements.inbox();
    return _SearchData(mine: mine, themes: themes, inbox: inbox);
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  List<CityFragment> _applyFilters(List<CityFragment> all) {
    final q = _queryCtrl.text.trim();
    return all.where((f) {
      if (q.isNotEmpty) {
        final hay = '${f.title} ${f.description} ${f.address ?? ''}';
        if (!hay.toLowerCase().contains(q.toLowerCase())) return false;
      }
      if (_selectedThemes.isNotEmpty &&
          !f.themeIds.any(_selectedThemes.contains)) {
        return false;
      }
      if (_selectedDistricts.isNotEmpty &&
          !_selectedDistricts.contains(f.district)) {
        return false;
      }
      if (_timeBucket != null) {
        final bucket = _bucketOf(f.createdAt.hour);
        if (bucket != _timeBucket) return false;
      }
      if (_visibility != null && f.visibility != _visibility) return false;
      return true;
    }).toList();
  }

  TimeOfDayBucket _bucketOf(int hour) {
    if (hour >= 5 && hour < 10) return TimeOfDayBucket.dawn;
    if (hour >= 10 && hour < 17) return TimeOfDayBucket.day;
    if (hour >= 17 && hour < 22) return TimeOfDayBucket.dusk;
    return TimeOfDayBucket.night;
  }

  void _clearFilters() => setState(() {
        _selectedThemes.clear();
        _selectedDistricts.clear();
        _timeBucket = null;
        _visibility = null;
        _queryCtrl.clear();
      });

  bool get _hasActiveFilters =>
      _selectedThemes.isNotEmpty ||
      _selectedDistricts.isNotEmpty ||
      _timeBucket != null ||
      _visibility != null ||
      _queryCtrl.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bottomSafeArea: false,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppColors.background.withValues(alpha: 0.85),
        border: null,
        middle: Text(
          _mode == _Mode.inbox ? '整理箱' : '搜尋我的圖鑑',
          style: AppTextStyles.sectionTitle,
        ),
      ),
      child: FutureBuilder<_SearchData>(
        future: _data,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CupertinoActivityIndicator());
          }
          final d = snap.data!;
          final filtered = _mode == _Mode.inbox
              ? d.inbox
              : _applyFilters(d.mine);

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxxl,
            ),
            children: [
              AppSegmentedControl<_Mode>(
                selected: _mode,
                onChanged: (m) => setState(() => _mode = m),
                segments: [
                  const AppSegment(
                      label: '搜尋',
                      value: _Mode.search,
                      icon: CupertinoIcons.search),
                  AppSegment(
                    label: '整理箱 ${d.inbox.isEmpty ? '' : '(${d.inbox.length})'}'
                        .trim(),
                    value: _Mode.inbox,
                    icon: CupertinoIcons.tray,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_mode == _Mode.search) ...[
                CupertinoSearchTextField(
                  controller: _queryCtrl,
                  placeholder: '搜尋標題、描述、地址',
                ),
                const SizedBox(height: AppSpacing.lg),
                _filterBlock(d.themes),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Text(
                      '${filtered.length} 個結果',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (_hasActiveFilters)
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 0),
                        onPressed: _clearFilters,
                        child: Text(
                          '清除全部',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
              ] else ...[
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  color: AppColors.warning.withValues(alpha: 0.10),
                  child: Row(
                    children: [
                      const Icon(CupertinoIcons.tray_arrow_up,
                          color: AppColors.warning, size: 16),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          '這些是少了主題或描述的碎片，補上之後就會回到圖鑑。',
                          style: AppTextStyles.caption,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (filtered.isEmpty)
                AppEmptyState(
                  icon: _mode == _Mode.inbox
                      ? CupertinoIcons.tray
                      : CupertinoIcons.search,
                  title: _mode == _Mode.inbox
                      ? '整理箱是空的'
                      : '沒有符合條件的碎片',
                  body: _mode == _Mode.inbox
                      ? '所有碎片都已經有主題和描述。'
                      : '試試清除幾個篩選條件，或換個關鍵字。',
                  actionLabel: _mode == _Mode.search && _hasActiveFilters
                      ? '清除篩選'
                      : null,
                  onAction: _hasActiveFilters ? _clearFilters : null,
                )
              else
                ...filtered.map((f) => Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppSpacing.md),
                      child: CityFragmentCard(
                        fragment: f,
                        compact: true,
                        onTap: () => Navigator.of(context).push(
                          CupertinoPageRoute(
                            builder: (_) =>
                                FragmentDetailPage(fragment: f),
                          ),
                        ),
                      ),
                    )),
            ],
          );
        },
      ),
    );
  }

  Widget _filterBlock(List<CityTheme> themes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _filterLabel('主題'),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: themes.map((t) {
            final selected = _selectedThemes.contains(t.id);
            return AppChip(
              label: t.name,
              icon: t.icon,
              color: t.color,
              selected: selected,
              tonal: false,
              onTap: () => setState(() {
                if (selected) {
                  _selectedThemes.remove(t.id);
                } else {
                  _selectedThemes.add(t.id);
                }
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.md),
        _filterLabel('行政區'),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: allTaipeiDistrictNames.map((name) {
            final selected = _selectedDistricts.contains(name);
            return AppChip(
              label: name,
              selected: selected,
              tonal: false,
              onTap: () => setState(() {
                if (selected) {
                  _selectedDistricts.remove(name);
                } else {
                  _selectedDistricts.add(name);
                }
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.md),
        _filterLabel('時間段'),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: TimeOfDayBucket.values.map((b) {
            final selected = _timeBucket == b;
            return AppChip(
              label: '${b.label} ${b.hourRange}',
              selected: selected,
              tonal: false,
              onTap: () => setState(() {
                _timeBucket = selected ? null : b;
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.md),
        _filterLabel('可見性'),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: FragmentVisibility.values.map((v) {
            final selected = _visibility == v;
            final label = switch (v) {
              FragmentVisibility.public => '公開',
              FragmentVisibility.friends => '朋友',
              FragmentVisibility.private => '私人',
            };
            return AppChip(
              label: label,
              selected: selected,
              tonal: false,
              onTap: () => setState(() {
                _visibility = selected ? null : v;
              }),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _filterLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _SearchData {
  final List<CityFragment> mine;
  final List<CityTheme> themes;
  final List<CityFragment> inbox;
  _SearchData({
    required this.mine,
    required this.themes,
    required this.inbox,
  });
}
