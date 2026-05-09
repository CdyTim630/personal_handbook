import 'achievement_engine.dart';

class CityPersona {
  final String id;
  final String name;
  final String description;
  final String reason;

  const CityPersona({
    required this.id,
    required this.name,
    required this.description,
    required this.reason,
  });
}

/// Derives a city persona from an [AchievementSnapshot].
///
/// Rule precedence (first match wins):
/// 1. Strong time-of-day skew (≥ 40% of fragments in one bucket)
/// 2. Strong theme skew (≥ 25% of fragments in one theme)
/// 3. Strong district skew (≥ 30% in one district)
/// 4. Fallback: 巷弄觀察者
class PersonaService {
  PersonaService._();

  static CityPersona derive(AchievementSnapshot s) {
    final total = s.totalFragments;
    if (total == 0) {
      return const CityPersona(
        id: 'newcomer',
        name: '剛開始的人',
        description: '城市還沒對你說話。',
        reason: '收集第一個碎片就會有人格了。',
      );
    }

    // Time-of-day skew
    final timeEntries = s.timeProgress.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topTime = timeEntries.first;
    final timeRatio = topTime.value / total;
    if (timeRatio >= 0.40) {
      switch (topTime.key) {
        case TimeOfDayBucket.dawn:
          return CityPersona(
            id: 'morning_recorder',
            name: '清晨記錄員',
            description: '你跟早餐店一起醒來。',
            reason:
                '你 ${(timeRatio * 100).round()}% 的碎片都在 5–10 點之間。',
          );
        case TimeOfDayBucket.dusk:
          return CityPersona(
            id: 'sunset_watcher',
            name: '黃昏觀察者',
            description: '黃昏的台北色溫對你最友善。',
            reason:
                '你 ${(timeRatio * 100).round()}% 的碎片在 17–22 點之間。',
          );
        case TimeOfDayBucket.night:
          return const CityPersona(
            id: 'night_philosopher',
            name: '深夜便利商店哲學家',
            description: '23 點之後的台北是另一座城市。',
            reason: '你的碎片大多誕生在深夜。',
          );
        case TimeOfDayBucket.day:
          // fall through to theme check; daytime alone is too ordinary
          break;
      }
    }

    // Theme skew
    final topTheme = s.topTheme;
    if (topTheme != null && topTheme.count / total >= 0.25) {
      final t = topTheme.theme.id;
      return switch (t) {
        'rainy_taipei' => CityPersona(
            id: 'rain_recorder',
            name: '雨天記錄員',
            description: '別人躲雨，你拍雨。',
            reason:
                '你最常收集的是雨天台北（${topTheme.count} 片）。',
          ),
        'old_signboard' => CityPersona(
            id: 'sign_hunter',
            name: '老招牌獵人',
            description: '你看得見招牌底下的時間。',
            reason:
                '你最常收集的是老招牌（${topTheme.count} 片）。',
          ),
        'breakfast' => CityPersona(
            id: 'breakfast_resident',
            name: '早餐店居民',
            description: '你跟蛋餅一起認識台北。',
            reason:
                '你最常收集的是早餐店（${topTheme.count} 片）。',
          ),
        'alley' => CityPersona(
            id: 'alley_observer',
            name: '巷弄觀察者',
            description: '你能在地圖告訴你之前先轉進去。',
            reason: '你最常收集的是巷弄（${topTheme.count} 片）。',
          ),
        'metro' => CityPersona(
            id: 'metro_wanderer',
            name: '捷運流浪者',
            description: '12 條線都被你下車過。',
            reason:
                '你最常收集的是捷運站（${topTheme.count} 片）。',
          ),
        'cafe' => CityPersona(
            id: 'cafe_resident',
            name: '咖啡店居民',
            description: '老闆認得你喜歡的烘焙度。',
            reason: '你最常收集的是咖啡店（${topTheme.count} 片）。',
          ),
        'street_cat' => CityPersona(
            id: 'cat_friend',
            name: '街貓朋友',
            description: '你不打擾，所以牠願意停下來。',
            reason: '你最常收集的是街貓（${topTheme.count} 片）。',
          ),
        'market' => CityPersona(
            id: 'market_hunter',
            name: '市場獵人',
            description: '剁肉聲是你最熟悉的城市節奏。',
            reason: '你最常收集的是市場（${topTheme.count} 片）。',
          ),
        'riverside' => CityPersona(
            id: 'riverside_phil',
            name: '河堤哲學家',
            description: '你需要一條河來幫你排版這個禮拜。',
            reason: '你最常收集的是河堤（${topTheme.count} 片）。',
          ),
        _ => CityPersona(
            id: 'theme_${topTheme.theme.id}',
            name: '${topTheme.theme.name}愛好者',
            description: '一個主題的虔誠收藏者。',
            reason:
                '你最常收集的是${topTheme.theme.name}（${topTheme.count} 片）。',
          ),
      };
    }

    // District skew
    final topD = s.topDistrict;
    if (topD != null && topD.count / total >= 0.30) {
      return CityPersona(
        id: 'district_${topD.name}',
        name: '${topD.name}駐點',
        description: '你跟這個區有一種日常的默契。',
        reason: '你 ${topD.count} 個碎片都在${topD.name}。',
      );
    }

    return const CityPersona(
      id: 'urban_walker',
      name: '都市散步者',
      description: '你不偏食，整座台北都是你的素材。',
      reason: '你的收集分散在很多主題、很多區、很多時段。',
    );
  }
}
