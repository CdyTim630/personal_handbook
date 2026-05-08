import 'package:flutter/cupertino.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/city_fragment_card.dart';
import '../../data/mock/mock_fragments.dart';
import '../../data/mock/mock_themes.dart';
import '../../domain/models/city_fragment.dart';
import '../../domain/models/city_theme.dart';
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

  static const _taipei = LatLng(25.0478, 121.5318);

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  List<CityFragment> get _filteredFragments {
    final all = MockFragments.all;
    if (_activeThemeId == null) return all;
    return all.where((f) => f.themeIds.contains(_activeThemeId)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: _taipei,
              initialZoom: 13.5,
              minZoom: 11,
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
              MarkerLayer(
                markers: _filteredFragments
                    .where((f) => f.location != null)
                    .map(_buildMarker)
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
              child: _Header(),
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
                    itemCount: MockThemes.all.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (_, i) {
                      if (i == 0) {
                        return AppChip(
                          label: '全部',
                          icon: CupertinoIcons.square_grid_2x2,
                          selected: _activeThemeId == null,
                          onTap: () => setState(() => _activeThemeId = null),
                          tonal: false,
                        );
                      }
                      final theme = MockThemes.all[i - 1];
                      final selected = _activeThemeId == theme.id;
                      return AppChip(
                        label: theme.name,
                        icon: theme.icon,
                        color: theme.color,
                        selected: selected,
                        onTap: () => setState(() {
                          _activeThemeId = selected ? null : theme.id;
                        }),
                        tonal: false,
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
              onLocate: () => _mapController.move(_taipei, 13.5),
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
                onTap: () {
                  Navigator.of(context).push(
                    CupertinoPageRoute(
                      builder: (_) =>
                          FragmentDetailPage(fragment: _selected!),
                    ),
                  );
                },
                child: CityFragmentCard(
                  fragment: _selected!,
                  compact: true,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Marker _buildMarker(CityFragment f) {
    final theme = f.themeIds.isNotEmpty
        ? MockThemes.byId(f.themeIds.first)
        : MockThemes.all.first;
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
                  border:
                      Border.all(color: AppColors.surface, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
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
          const Icon(CupertinoIcons.search, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '探索台北的角落',
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '台北',
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
          Container(
            width: 24,
            height: 0.5,
            color: AppColors.divider,
          ),
          _ctlButton(CupertinoIcons.minus, onZoomOut),
          Container(
            width: 24,
            height: 0.5,
            color: AppColors.divider,
          ),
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
