import '../models/city_fragment.dart';
import '../models/city_theme.dart';

/// Pure-Dart engine that derives badges, levels, and stats from a list
/// of fragments. Holds no UI state — page widgets call [compute] once
/// and consume the snapshot.
class AchievementEngine {
  AchievementEngine._();

  static AchievementSnapshot compute({
    required List<CityFragment> myFragments,
    required List<CityTheme> themes,
    required DateTime now,
  }) {
    return AchievementSnapshot(
      themeProgress: _themeProgress(myFragments, themes),
      districtProgress: _districtProgress(myFragments),
      timeProgress: _timeProgress(myFragments),
      rarityCounts: _rarityCounts(myFragments),
      behaviorBadges: _behaviorBadges(myFragments, now),
      streak: _streak(myFragments, now),
      totalFragments: myFragments.length,
      tasksCompleted: myFragments.where((f) => f.taskId != null).length,
    );
  }

  static List<ThemeProgress> _themeProgress(
      List<CityFragment> mine, List<CityTheme> themes) {
    return themes.map((t) {
      final count = mine.where((f) => f.themeIds.contains(t.id)).length;
      return ThemeProgress(theme: t, count: count);
    }).toList()
      ..sort((a, b) => b.count.compareTo(a.count));
  }

  static List<DistrictBucket> _districtProgress(List<CityFragment> mine) {
    final byDistrict = <String, int>{};
    for (final f in mine) {
      byDistrict.update(f.district, (v) => v + 1, ifAbsent: () => 1);
    }
    final entries = byDistrict.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries
        .map((e) => DistrictBucket(name: e.key, count: e.value))
        .toList();
  }

  static Map<TimeOfDayBucket, int> _timeProgress(List<CityFragment> mine) {
    final result = <TimeOfDayBucket, int>{
      for (final b in TimeOfDayBucket.values) b: 0,
    };
    for (final f in mine) {
      result.update(_bucketOf(f.createdAt.hour), (v) => v + 1);
    }
    return result;
  }

  static TimeOfDayBucket _bucketOf(int hour) {
    if (hour >= 5 && hour < 10) return TimeOfDayBucket.dawn;
    if (hour >= 10 && hour < 17) return TimeOfDayBucket.day;
    if (hour >= 17 && hour < 22) return TimeOfDayBucket.dusk;
    return TimeOfDayBucket.night;
  }

  static Map<FragmentRarity, int> _rarityCounts(List<CityFragment> mine) {
    final result = <FragmentRarity, int>{
      for (final r in FragmentRarity.values) r: 0,
    };
    for (final f in mine) {
      result.update(f.rarity, (v) => v + 1);
    }
    return result;
  }

  static List<BehaviorBadge> _behaviorBadges(
      List<CityFragment> mine, DateTime now) {
    final all = <BehaviorBadge>[];

    all.add(BehaviorBadge(
      id: 'first_fragment',
      name: '第一片碎片',
      description: '你開始收集了。',
      earned: mine.isNotEmpty,
      icon: 'sparkles',
    ));

    final rainCount = mine
        .where((f) => f.themeIds.contains('rainy_taipei'))
        .length;
    all.add(BehaviorBadge(
      id: 'rain_walker',
      name: '雨天行者',
      description: '收集 5 個雨天碎片。',
      earned: rainCount >= 5,
      progress: rainCount / 5,
      icon: 'cloud_rain',
    ));

    final signCount = mine
        .where((f) => f.themeIds.contains('old_signboard'))
        .length;
    all.add(BehaviorBadge(
      id: 'sign_hunter',
      name: '招牌獵人',
      description: '收集 10 個老招牌。',
      earned: signCount >= 10,
      progress: signCount / 10,
      icon: 'tag',
    ));

    final lateNightCount = mine
        .where((f) => f.themeIds.contains('late_night'))
        .length;
    all.add(BehaviorBadge(
      id: 'night_walker',
      name: '深夜散步者',
      description: '在 23 點後完成 3 個收藏。',
      earned: lateNightCount >= 3,
      progress: lateNightCount / 3,
      icon: 'moon_stars',
    ));

    final riverCount = mine
        .where((f) => f.themeIds.contains('riverside'))
        .length;
    all.add(BehaviorBadge(
      id: 'riverside_phil',
      name: '河堤哲學家',
      description: '在河堤累積 5 個碎片。',
      earned: riverCount >= 5,
      progress: riverCount / 5,
      icon: 'drop',
    ));

    final alleyCount =
        mine.where((f) => f.themeIds.contains('alley')).length;
    all.add(BehaviorBadge(
      id: 'alley_expert',
      name: '巷弄專家',
      description: '收集 20 個巷弄碎片。',
      earned: alleyCount >= 20,
      progress: alleyCount / 20,
      icon: 'map',
    ));

    final marketCount =
        mine.where((f) => f.themeIds.contains('market')).length;
    all.add(BehaviorBadge(
      id: 'market_hunter',
      name: '市場獵人',
      description: '記錄 5 個市場。',
      earned: marketCount >= 5,
      progress: marketCount / 5,
      icon: 'bag',
    ));

    final metroDistricts = mine
        .where((f) => f.themeIds.contains('metro'))
        .map((f) => f.district)
        .toSet();
    all.add(BehaviorBadge(
      id: 'metro_commuter',
      name: '台北通勤者',
      description: '在 6 個不同區的捷運站完成收藏。',
      earned: metroDistricts.length >= 6,
      progress: metroDistricts.length / 6,
      icon: 'tram_fill',
    ));

    final taskDone = mine.where((f) => f.taskId != null).length;
    all.add(BehaviorBadge(
      id: 'task_runner',
      name: '任務跑者',
      description: '完成 10 個任務。',
      earned: taskDone >= 10,
      progress: taskDone / 10,
      icon: 'flag',
    ));

    final streak = _streak(mine, now);
    all.add(BehaviorBadge(
      id: 'seven_streak',
      name: '探索熱情',
      description: '連續 7 天收集。',
      earned: streak >= 7,
      progress: streak / 7,
      icon: 'flame',
    ));

    final rareCount = mine
        .where((f) => f.rarity.index >= FragmentRarity.rare.index)
        .length;
    all.add(BehaviorBadge(
      id: 'rare_finder',
      name: '稀有獵人',
      description: '收集 5 個稀有以上的碎片。',
      earned: rareCount >= 5,
      progress: rareCount / 5,
      icon: 'sparkles',
    ));

    final cafeCount =
        mine.where((f) => f.themeIds.contains('cafe')).length;
    all.add(BehaviorBadge(
      id: 'cafe_resident',
      name: '咖啡店居民',
      description: '收集 8 個咖啡店。',
      earned: cafeCount >= 8,
      progress: cafeCount / 8,
      icon: 'flame',
    ));

    return all;
  }

  /// Number of consecutive days (counting back from `now`) on which the
  /// user has at least one fragment.
  static int _streak(List<CityFragment> mine, DateTime now) {
    if (mine.isEmpty) return 0;
    final byDay = <String>{};
    for (final f in mine) {
      byDay.add(_dayKey(f.createdAt));
    }
    var streak = 0;
    for (var i = 0; i < 365; i++) {
      final d = now.subtract(Duration(days: i));
      if (byDay.contains(_dayKey(d))) {
        streak++;
      } else {
        if (i == 0) {
          // allow today to be empty — count from yesterday
          continue;
        }
        break;
      }
    }
    return streak;
  }

  static String _dayKey(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
}

class AchievementSnapshot {
  final List<ThemeProgress> themeProgress;
  final List<DistrictBucket> districtProgress;
  final Map<TimeOfDayBucket, int> timeProgress;
  final Map<FragmentRarity, int> rarityCounts;
  final List<BehaviorBadge> behaviorBadges;
  final int streak;
  final int totalFragments;
  final int tasksCompleted;

  const AchievementSnapshot({
    required this.themeProgress,
    required this.districtProgress,
    required this.timeProgress,
    required this.rarityCounts,
    required this.behaviorBadges,
    required this.streak,
    required this.totalFragments,
    required this.tasksCompleted,
  });

  int get earnedBadgeCount =>
      behaviorBadges.where((b) => b.earned).length;

  int get totalBadgeCount => behaviorBadges.length;

  ThemeProgress? get topTheme =>
      themeProgress.isEmpty ? null : themeProgress.first;

  DistrictBucket? get topDistrict =>
      districtProgress.isEmpty ? null : districtProgress.first;

  TimeOfDayBucket get dominantTime {
    if (timeProgress.values.every((v) => v == 0)) return TimeOfDayBucket.day;
    final entries = timeProgress.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.first.key;
  }
}

class ThemeProgress {
  final CityTheme theme;
  final int count;
  const ThemeProgress({required this.theme, required this.count});

  double get ratio => (count / theme.targetCount).clamp(0.0, 1.0);

  /// Lv1 = 25% of target, Lv2 = 50%, Lv3 = 100%.
  int get level {
    if (ratio >= 1.0) return 3;
    if (ratio >= 0.5) return 2;
    if (ratio >= 0.25) return 1;
    return 0;
  }
}

class DistrictBucket {
  final String name;
  final int count;
  const DistrictBucket({required this.name, required this.count});
}

enum TimeOfDayBucket { dawn, day, dusk, night }

extension TimeOfDayBucketX on TimeOfDayBucket {
  String get label => switch (this) {
        TimeOfDayBucket.dawn => '清晨',
        TimeOfDayBucket.day => '白日',
        TimeOfDayBucket.dusk => '黃昏',
        TimeOfDayBucket.night => '深夜',
      };

  String get hourRange => switch (this) {
        TimeOfDayBucket.dawn => '5–10',
        TimeOfDayBucket.day => '10–17',
        TimeOfDayBucket.dusk => '17–22',
        TimeOfDayBucket.night => '22–5',
      };
}

class BehaviorBadge {
  final String id;
  final String name;
  final String description;
  final bool earned;
  final double progress;
  final String icon;

  const BehaviorBadge({
    required this.id,
    required this.name,
    required this.description,
    required this.earned,
    this.progress = 0,
    required this.icon,
  });

  double get displayProgress {
    if (earned) return 1.0;
    return progress.clamp(0.0, 1.0);
  }
}
