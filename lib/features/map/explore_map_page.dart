import 'package:flutter/cupertino.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/city_fragment_card.dart';
import '../../data/mock/taipei_districts.dart';
import '../../data/repositories/mock_user_repository.dart'
    show allTaipeiDistrictNames;
import '../../domain/models/city_fragment.dart';
import '../../domain/models/city_theme.dart';
import '../../domain/repositories/user_repository.dart';
import '../fragment_detail/fragment_detail_page.dart';

class ExploreMapPage extends StatefulWidget {
  const ExploreMapPage({super.key});

  @override
  State<ExploreMapPage> createState() => _ExploreMapPageState();
}

class _ExploreMapPageState extends State<ExploreMapPage> {
  final _mapController = MapController();
  String? _activeThemeId;
  CityFragment? _selected;
  bool _showFog = true;
  Future<_MapData>? _data;

  static const _taipei = LatLng(25.0478, 121.5318);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<_MapData> _load() async {
    final s = context.services;
    final all = await s.fragments.all();
    final themes = await s.themes.all();
    final districts = await s.achievements
        .districts(allDistrictNames: allTaipeiDistrictNames);
    return _MapData(
      fragments: all,
      themes: themes,
      districts: districts,
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  List<CityFragment> _filtered(_MapData d) {
    if (_activeThemeId == null) return d.fragments;
    return d.fragments
        .where((f) => f.themeIds.contains(_activeThemeId))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      child: FutureBuilder<_MapData>(
        future: _data,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CupertinoActivityIndicator());
          }
          final d = snap.data!;
          final filtered = _filtered(d);

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: _taipei,
                  initialZoom: 12.6,
                  minZoom: 10,
                  maxZoom: 18,
                  backgroundColor: AppColors.background,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
                    subdomains: const ['a', 'b', 'c', 'd'],
                    userAgentPackageName: 'com.cityfragments.app',
                    tileBuilder: (context, child, tile) {
                      return ColorFiltered(
                        colorFilter: const ColorFilter.matrix([
                          0.95, 0, 0, 0, 8,
                          0, 0.93, 0, 0, 6,
                          0, 0, 0.90, 0, 4,
                          0, 0, 0, 1, 0,
                        ]),
                        child: child,
                      );
                    },
                  ),
                  if (_showFog) _fogLayer(d),
                  if (_showFog) _revealLayer(d),
                  _districtLabelsLayer(d),
                  MarkerLayer(
                    markers: filtered
                        .where((f) => f.location != null)
                        .map((f) => _buildMarker(d, f))
                        .toList(),
                  ),
                ],
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: _Header(
                    unlocked: d.districts.unlocked,
                    total: d.districts.total,
                    showFog: _showFog,
                    onToggleFog: () => setState(() => _showFog = !_showFog),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 96),
                    child: SizedBox(
                      height: 40,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        scrollDirection: Axis.horizontal,
                        itemCount: d.themes.length + 1,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: 6),
                        itemBuilder: (_, i) {
                          if (i == 0) {
                            return AppChip(
                              label: '全部',
                              icon: CupertinoIcons.square_grid_2x2,
                              selected: _activeThemeId == null,
                              tonal: false,
                              onTap: () =>
                                  setState(() => _activeThemeId = null),
                            );
                          }
                          final theme = d.themes[i - 1];
                          final selected = _activeThemeId == theme.id;
                          return AppChip(
                            label: theme.name,
                            icon: theme.icon,
                            color: theme.color,
                            selected: selected,
                            tonal: false,
                            onTap: () => setState(() {
                              _activeThemeId =
                                  selected ? null : theme.id;
                            }),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: AppSpacing.lg,
                bottom: _selected != null ? 320 : 100,
                child: _MapControls(
                  onLocate: () => _mapController.move(_taipei, 13.0),
                  onZoomIn: () => _mapController.move(
                    _mapController.camera.center,
                    _mapController.camera.zoom + 1,
                  ),
                  onZoomOut: () => _mapController.move(
                    _mapController.camera.center,
                    _mapController.camera.zoom - 1,
                  ),
                ),
              ),
              if (_selected != null)
                Positioned(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: 90,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      CupertinoPageRoute(
                        builder: (_) =>
                            FragmentDetailPage(fragment: _selected!),
                      ),
                    ),
                    child: CityFragmentCard(
                      fragment: _selected!,
                      compact: true,
                    ),
                  ),
                ),
              if (_selected == null)
                Positioned(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: 96,
                  child: _LegendBar(
                    unlocked: d.districts.unlocked,
                    total: d.districts.total,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  PolygonLayer _fogLayer(_MapData d) {
    // Cover unlocked districts with a faint tint, locked ones with a heavier
    // fog so the user can feel the boundary.
    final polygons = <Polygon>[];
    for (final district in TaipeiDistricts.all) {
      final progress =
          d.districts.all.firstWhere((p) => p.name == district.name,
              orElse: () => const DistrictProgress(
                    name: '',
                    fragmentCount: 0,
                    exploredRatio: 0,
                    unlocked: false,
                  ));
      final unlocked = progress.unlocked;
      polygons.add(
        Polygon(
          points: district.polygon,
          color: unlocked
              ? AppColors.success.withValues(alpha: 0.06)
              : AppColors.ink.withValues(alpha: 0.32),
          borderColor: unlocked
              ? AppColors.success.withValues(alpha: 0.4)
              : AppColors.ink.withValues(alpha: 0.55),
          borderStrokeWidth: 1,
        ),
      );
    }
    return PolygonLayer(polygons: polygons);
  }

  CircleLayer _revealLayer(_MapData d) {
    // Each personal fragment "burns through" the fog with a soft halo.
    return CircleLayer(
      circles: d.fragments
          .where((f) => f.userId == 'u_me' && f.location != null)
          .map((f) => CircleMarker(
                point: f.location!,
                radius: 200,
                useRadiusInMeter: true,
                color: AppColors.background.withValues(alpha: 0.85),
                borderColor: AppColors.primary.withValues(alpha: 0.3),
                borderStrokeWidth: 1,
              ))
          .toList(),
    );
  }

  MarkerLayer _districtLabelsLayer(_MapData d) {
    final markers = <Marker>[];
    for (final district in TaipeiDistricts.all) {
      final progress = d.districts.all.firstWhere(
        (p) => p.name == district.name,
        orElse: () => const DistrictProgress(
            name: '', fragmentCount: 0, exploredRatio: 0, unlocked: false),
      );
      markers.add(
        Marker(
          point: district.center,
          width: 90,
          height: 28,
          child: _DistrictLabel(
            name: district.name,
            unlocked: progress.unlocked,
            count: progress.fragmentCount,
          ),
        ),
      );
    }
    return MarkerLayer(markers: markers);
  }

  Marker _buildMarker(_MapData d, CityFragment f) {
    final theme = f.themeIds.isNotEmpty
        ? d.themes.firstWhere(
            (t) => t.id == f.themeIds.first,
            orElse: () => d.themes.first,
          )
        : d.themes.first;
    final selected = _selected?.id == f.id;
    return Marker(
      point: f.location!,
      width: selected ? 44 : 36,
      height: selected ? 44 : 36,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        onTap: () => setState(() => _selected = f),
        child: _MarkerPin(
          theme: theme,
          isMine: f.userId == 'u_me',
          selected: selected,
        ),
      ),
    );
  }
}

class _MapData {
  final List<CityFragment> fragments;
  final List<CityTheme> themes;
  final DistrictExploration districts;
  _MapData({
    required this.fragments,
    required this.themes,
    required this.districts,
  });
}

class _DistrictLabel extends StatelessWidget {
  final String name;
  final bool unlocked;
  final int count;

  const _DistrictLabel({
    required this.name,
    required this.unlocked,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: unlocked
              ? AppColors.success.withValues(alpha: 0.5)
              : AppColors.divider,
          width: 0.6,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            unlocked ? CupertinoIcons.checkmark_seal_fill : CupertinoIcons.lock,
            size: 9,
            color: unlocked ? AppColors.success : AppColors.textTertiary,
          ),
          const SizedBox(width: 3),
          Text(
            name,
            style: AppTextStyles.tag.copyWith(
              color: unlocked
                  ? AppColors.textPrimary
                  : AppColors.textTertiary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (unlocked && count > 0) ...[
            const SizedBox(width: 3),
            Text(
              '$count',
              style: AppTextStyles.tag.copyWith(
                color: AppColors.primary,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MarkerPin extends StatelessWidget {
  final CityTheme theme;
  final bool isMine;
  final bool selected;

  const _MarkerPin({
    required this.theme,
    required this.isMine,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final size = selected ? 44.0 : 36.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: theme.color,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.surface,
          width: selected ? 3 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.color.withValues(alpha: 0.4),
            blurRadius: selected ? 16 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            theme.icon,
            color: AppColors.surface,
            size: selected ? 20 : 16,
          ),
          if (isMine)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final int unlocked;
  final int total;
  final bool showFog;
  final VoidCallback onToggleFog;

  const _Header({
    required this.unlocked,
    required this.total,
    required this.showFog,
    required this.onToggleFog,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(
              CupertinoIcons.compass_fill,
              size: 16,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('已探索台北', style: AppTextStyles.caption),
                Text(
                  '$unlocked / $total 個行政區',
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onToggleFog,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: showFog
                    ? AppColors.primary.withValues(alpha: 0.14)
                    : AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                children: [
                  Icon(
                    showFog ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                    size: 12,
                    color: showFog
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    showFog ? '迷霧' : '全圖',
                    style: AppTextStyles.tag.copyWith(
                      color: showFog
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendBar extends StatelessWidget {
  final int unlocked;
  final int total;
  const _LegendBar({required this.unlocked, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          _legendDot(AppColors.success.withValues(alpha: 0.6), '已探索'),
          const SizedBox(width: AppSpacing.md),
          _legendDot(AppColors.ink.withValues(alpha: 0.4), '迷霧未解'),
          const Spacer(),
          Text(
            '收一個碎片，照亮 200 公尺',
            style: AppTextStyles.caption.copyWith(
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

class _MapControls extends StatelessWidget {
  final VoidCallback onLocate;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const _MapControls({
    required this.onLocate,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          _ctlButton(CupertinoIcons.add, onZoomIn),
          Container(width: 24, height: 0.5, color: AppColors.divider),
          _ctlButton(CupertinoIcons.minus, onZoomOut),
          Container(width: 24, height: 0.5, color: AppColors.divider),
          _ctlButton(CupertinoIcons.location, onLocate),
        ],
      ),
    );
  }

  Widget _ctlButton(IconData icon, VoidCallback onTap) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(0, 0),
      onPressed: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(icon, color: AppColors.textPrimary, size: 18),
      ),
    );
  }
}
