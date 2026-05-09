import 'package:flutter/cupertino.dart';

import '../../core/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/city_fragment_card.dart';
import '../../domain/models/city_fragment.dart';
import '../../domain/models/friend.dart';
import '../fragment_detail/fragment_detail_page.dart';

class WantToGoPage extends StatefulWidget {
  const WantToGoPage({super.key});

  @override
  State<WantToGoPage> createState() => _WantToGoPageState();
}

class _WantToGoPageState extends State<WantToGoPage> {
  Future<_WantData>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<_WantData> _load() async {
    final s = context.services;
    final entries = await s.social.wantToGo();
    final all = await s.fragments.all();
    final byId = {for (final f in all) f.id: f};
    return _WantData(
      entries: entries,
      fragmentsById: byId,
    );
  }

  void _remove(String fragmentId) async {
    await context.services.social.removeFromWantToGo(fragmentId);
    setState(() => _data = _load());
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bottomSafeArea: false,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppColors.background.withValues(alpha: 0.85),
        border: null,
        middle: Text('想去清單', style: AppTextStyles.sectionTitle),
      ),
      child: FutureBuilder<_WantData>(
        future: _data,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CupertinoActivityIndicator());
          }
          final d = snap.data!;
          if (d.entries.isEmpty) {
            return AppEmptyState(
              icon: CupertinoIcons.bookmark,
              title: '想去清單還是空的',
              body: '在朋友碎片詳情點「想去這裡」就會出現在這裡。',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xxxl,
            ),
            itemBuilder: (_, i) {
              final entry = d.entries[i];
              final fragment = d.fragmentsById[entry.fragmentId];
              if (fragment == null) {
                return const SizedBox.shrink();
              }
              return _WantToGoTile(
                entry: entry,
                fragment: fragment,
                onRemove: () => _remove(entry.fragmentId),
              );
            },
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.md),
            itemCount: d.entries.length,
          );
        },
      ),
    );
  }
}

class _WantData {
  final List<WantToGoEntry> entries;
  final Map<String, CityFragment> fragmentsById;
  _WantData({required this.entries, required this.fragmentsById});
}

class _WantToGoTile extends StatelessWidget {
  final WantToGoEntry entry;
  final CityFragment fragment;
  final VoidCallback onRemove;

  const _WantToGoTile({
    required this.entry,
    required this.fragment,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (entry.note != null && entry.note!.isNotEmpty)
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            margin: const EdgeInsets.only(bottom: 6),
            color: AppColors.dawnGreen.withValues(alpha: 0.20),
            child: Row(
              children: [
                const Icon(
                  CupertinoIcons.bookmark_fill,
                  color: AppColors.success,
                  size: 14,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(entry.note!, style: AppTextStyles.caption),
                ),
              ],
            ),
          ),
        Stack(
          children: [
            CityFragmentCard(
              fragment: fragment,
              compact: true,
              onTap: () => Navigator.of(context).push(
                CupertinoPageRoute(
                  builder: (_) => FragmentDetailPage(fragment: fragment),
                ),
              ),
            ),
            Positioned(
              right: AppSpacing.md,
              top: AppSpacing.md,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 0),
                onPressed: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    CupertinoIcons.bookmark_fill,
                    size: 14,
                    color: AppColors.success,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
