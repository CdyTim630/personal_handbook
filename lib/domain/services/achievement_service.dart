import '../models/city_fragment.dart';
import '../repositories/fragment_repository.dart';
import '../repositories/theme_repository.dart';
import '../repositories/user_repository.dart';
import 'achievement_engine.dart';
import 'persona_service.dart';

export 'achievement_engine.dart'
    show
        AchievementSnapshot,
        ThemeProgress,
        DistrictBucket,
        TimeOfDayBucket,
        TimeOfDayBucketX,
        BehaviorBadge;
export 'persona_service.dart' show CityPersona;

/// Composes [FragmentRepository] + [ThemeRepository] with the
/// [AchievementEngine] and [PersonaService]. Page widgets call this
/// instead of running the engine themselves.
class AchievementService {
  final FragmentRepository fragments;
  final ThemeRepository themes;
  final DateTime Function() now;

  AchievementService({
    required this.fragments,
    required this.themes,
    DateTime Function()? now,
  }) : now = now ?? DateTime.now;

  Future<AchievementSnapshot> snapshot() async {
    final mine = await fragments.mine();
    final allThemes = await themes.all();
    return AchievementEngine.compute(
      myFragments: mine,
      themes: allThemes,
      now: now(),
    );
  }

  Future<CityPersona> persona() async {
    final snap = await snapshot();
    return PersonaService.derive(snap);
  }

  /// District progress derived from fragments. Replaces the old
  /// hardcoded list in [MockUserRepository.myDistricts]. Districts
  /// are unlocked once the user has at least one fragment in them.
  Future<DistrictExploration> districts({
    required List<String> allDistrictNames,
  }) async {
    final mine = await fragments.mine();
    final byDistrict = <String, int>{};
    for (final f in mine) {
      byDistrict.update(f.district, (v) => v + 1, ifAbsent: () => 1);
    }
    final maxCount = byDistrict.values.fold<int>(0, (a, b) => a > b ? a : b);

    final progress = allDistrictNames.map((name) {
      final count = byDistrict[name] ?? 0;
      // explored ratio loosely scaled against the user's most-collected
      // district so the bar feels meaningful even with low totals.
      final ratio = maxCount == 0 ? 0.0 : (count / maxCount);
      return DistrictProgress(
        name: name,
        fragmentCount: count,
        exploredRatio: ratio.clamp(0.0, 1.0),
        unlocked: count > 0,
      );
    }).toList();

    return DistrictExploration(
      all: progress,
      unlocked: progress.where((p) => p.unlocked).length,
      total: progress.length,
    );
  }

  Future<List<CityFragment>> recentByDistrict(String name,
      {int limit = 6}) async {
    final mine = await fragments.mine();
    final inD = mine.where((f) => f.district == name).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return inD.take(limit).toList();
  }

  Future<List<ThemeProgress>> topThemes({int limit = 3}) async {
    final s = await snapshot();
    return s.themeProgress.take(limit).toList();
  }

  /// Unfinished fragments — missing themes or with placeholder description.
  Future<List<CityFragment>> inbox() async {
    final mine = await fragments.mine();
    return mine.where((f) {
      final placeholderDesc =
          f.description.startsWith('一個來自') && f.description.endsWith('的瞬間。');
      return f.themeIds.isEmpty || placeholderDesc;
    }).toList();
  }
}

