import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';

import '../../core/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_progress_bar.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_segmented_control.dart';
import '../../core/widgets/city_illustration.dart';
import '../../data/mock/mock_themes.dart';
import '../../domain/models/city_fragment.dart';
import '../fragment_detail/fragment_detail_page.dart';

enum _Range { week, month, yearAgo }

class RecapPage extends StatefulWidget {
  const RecapPage({super.key});

  @override
  State<RecapPage> createState() => _RecapPageState();
}

class _RecapPageState extends State<RecapPage> {
  _Range _range = _Range.week;
  Future<List<CityFragment>>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= context.services.fragments.mine();
  }

  (DateTime, DateTime, String, String) _bounds() {
    final now = DateTime.now();
    switch (_range) {
      case _Range.week:
        final start = now.subtract(const Duration(days: 7));
        return (start, now, '這週', '過去 7 天');
      case _Range.month:
        final start = now.subtract(const Duration(days: 30));
        return (start, now, '這個月', '過去 30 天');
      case _Range.yearAgo:
        final from = DateTime(now.year - 1, now.month, now.day - 7);
        final to = DateTime(now.year - 1, now.month, now.day + 7);
        return (from, to, '一年前的這時候', '一年前 ±7 天');
    }
  }

  List<CityFragment> _within(List<CityFragment> all) {
    final (from, to, _, _) = _bounds();
    return all
        .where((f) =>
            f.createdAt.isAfter(from) && f.createdAt.isBefore(to))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bottomSafeArea: false,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppColors.background.withValues(alpha: 0.85),
        border: null,
        middle: Text('回顧', style: AppTextStyles.sectionTitle),
      ),
      child: FutureBuilder<List<CityFragment>>(
        future: _data,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CupertinoActivityIndicator());
          }
          final fragments = _within(snap.data!);
          final (_, _, title, subtitle) = _bounds();

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xxxl,
            ),
            children: [
              AppSegmentedControl<_Range>(
                selected: _range,
                onChanged: (v) => setState(() => _range = v),
                segments: const [
                  AppSegment(
                      label: '本週',
                      value: _Range.week,
                      icon: CupertinoIcons.calendar_today),
                  AppSegment(
                      label: '本月',
                      value: _Range.month,
                      icon: CupertinoIcons.calendar),
                  AppSegment(
                      label: '一年前',
                      value: _Range.yearAgo,
                      icon: CupertinoIcons.time_solid),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _hero(title: title, subtitle: subtitle, count: fragments.length),
              const SizedBox(height: AppSpacing.lg),
              if (fragments.isEmpty)
                AppEmptyState(
                  icon: CupertinoIcons.archivebox,
                  title: '$title還沒有東西',
                  body: _range == _Range.yearAgo
                      ? '一年前你還沒開始用城市碎片。'
                      : '出去走一走，下次回顧就會有故事。',
                )
              else ...[
                _summaryRow(fragments),
                const SizedBox(height: AppSpacing.lg),
                _districtBreakdown(fragments),
                const SizedBox(height: AppSpacing.lg),
                Text('那段時間的碎片', style: AppTextStyles.sectionTitle),
                const SizedBox(height: AppSpacing.md),
                ...fragments.map(_fragmentRow),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _hero({
    required String title,
    required String subtitle,
    required int count,
  }) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Stack(
          children: [
            const SizedBox(
              height: 140,
              width: double.infinity,
              child: CityIllustration(scene: CityScene.riverside),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                    colors: [
                      AppColors.ink.withValues(alpha: 0.45),
                      AppColors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 140,
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg + 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      subtitle.toUpperCase(),
                      style: AppTextStyles.eyebrow.copyWith(
                        color: AppColors.surface.withValues(alpha: 0.85),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$count',
                          style: AppTextStyles.heroTitle.copyWith(
                            color: AppColors.surface,
                            fontSize: 40,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            '個碎片',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.surface
                                  .withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      title,
                      style: AppTextStyles.cardTitle.copyWith(
                        color: AppColors.surface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(List<CityFragment> fragments) {
    final byTheme = <String, int>{};
    for (final f in fragments) {
      for (final id in f.themeIds) {
        byTheme.update(id, (v) => v + 1, ifAbsent: () => 1);
      }
    }
    final topThemes = byTheme.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final byDist = <String, int>{};
    for (final f in fragments) {
      byDist.update(f.district, (v) => v + 1, ifAbsent: () => 1);
    }
    final topDistrict = byDist.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('這段時間最常出現的', style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _summaryStat(
                label: '最常的主題',
                value: topThemes.isEmpty
                    ? '—'
                    : MockThemes.byId(topThemes.first.key).name,
                detail: topThemes.isEmpty
                    ? null
                    : '${topThemes.first.value} 次',
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _summaryStat(
                label: '最常的區',
                value: topDistrict.isEmpty
                    ? '—'
                    : topDistrict.first.key,
                detail: topDistrict.isEmpty
                    ? null
                    : '${topDistrict.first.value} 個',
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summaryStat({
    required String label,
    required String value,
    String? detail,
    required Color color,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      color: color.withValues(alpha: 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: 4),
          Text(value,
              style: AppTextStyles.cardTitle.copyWith(fontSize: 18)),
          if (detail != null) ...[
            const SizedBox(height: 2),
            Text(detail,
                style: AppTextStyles.caption.copyWith(color: color)),
          ],
        ],
      ),
    );
  }

  Widget _districtBreakdown(List<CityFragment> fragments) {
    final byDist = <String, int>{};
    for (final f in fragments) {
      byDist.update(f.district, (v) => v + 1, ifAbsent: () => 1);
    }
    if (byDist.isEmpty) return const SizedBox.shrink();
    final entries = byDist.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = entries.first.value;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('行政區分布', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          ...entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 64,
                      child: Text(e.key, style: AppTextStyles.caption),
                    ),
                    Expanded(
                      child: AppProgressBar(
                        progress: e.value / maxVal,
                        color: AppColors.primary,
                        height: 6,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${e.value}',
                        style: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _fragmentRow(CityFragment f) {
    final df = DateFormat('M/d HH:mm');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        onTap: () => Navigator.of(context).push(
          CupertinoPageRoute(
            builder: (_) => FragmentDetailPage(fragment: f),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Center(
                child: Text(
                  df.format(f.createdAt),
                  style: AppTextStyles.tag.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f.title,
                      style: AppTextStyles.body
                          .copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          f.district,
                          style: AppTextStyles.caption,
                        ),
                      ),
                      if (f.themeIds.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        AppChip(
                          label: MockThemes.byId(f.themeIds.first).name,
                          color: MockThemes.byId(f.themeIds.first).color,
                        ),
                      ],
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
}
