import 'package:flutter/cupertino.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/models/city_theme.dart';

class MockThemes {
  static const List<CityTheme> all = [
    CityTheme(
      id: 'rainy_taipei',
      name: '雨天台北',
      description: '潮濕、安靜、被屋簷收留的時刻。',
      icon: CupertinoIcons.cloud_rain,
      color: AppColors.rainBlue,
      targetCount: 20,
    ),
    CityTheme(
      id: 'old_signboard',
      name: '老招牌',
      description: '一個地方撐了三十年的證據。',
      icon: CupertinoIcons.tag,
      color: AppColors.oldSign,
      targetCount: 30,
    ),
    CityTheme(
      id: 'breakfast',
      name: '早餐店',
      description: '城市還沒醒透時，他們已經在了。',
      icon: CupertinoIcons.sun_haze,
      color: AppColors.marketYellow,
      targetCount: 25,
    ),
    CityTheme(
      id: 'alley',
      name: '巷弄',
      description: '地圖不會告訴你的那些角落。',
      icon: CupertinoIcons.map,
      color: AppColors.primary,
      targetCount: 40,
    ),
    CityTheme(
      id: 'metro',
      name: '捷運站',
      description: '12 條線，每一個出口都是一場小旅行。',
      icon: CupertinoIcons.tram_fill,
      color: AppColors.info,
      targetCount: 24,
    ),
    CityTheme(
      id: 'market',
      name: '市場',
      description: '這座城市最誠實的聲音。',
      icon: CupertinoIcons.bag,
      color: AppColors.warning,
      targetCount: 18,
    ),
    CityTheme(
      id: 'street_cat',
      name: '街貓',
      description: '不打擾的禮貌，是台北人的修養。',
      icon: CupertinoIcons.paw,
      color: AppColors.primaryLight,
      targetCount: 30,
    ),
    CityTheme(
      id: 'arcade',
      name: '騎樓',
      description: '雨來了，大家就被城市暫時收留。',
      icon: CupertinoIcons.house,
      color: AppColors.mossGreen,
      targetCount: 22,
    ),
    CityTheme(
      id: 'late_night',
      name: '深夜',
      description: '這個時間還亮著的，都有故事。',
      icon: CupertinoIcons.moon_stars,
      color: AppColors.nightInk,
      targetCount: 20,
    ),
    CityTheme(
      id: 'riverside',
      name: '河堤',
      description: '台北最寬的安靜。',
      icon: CupertinoIcons.drop,
      color: AppColors.success,
      targetCount: 15,
    ),
    CityTheme(
      id: 'cafe',
      name: '咖啡店',
      description: '台北每平方公里 3.2 家，有一家是你的。',
      icon: CupertinoIcons.flame,
      color: AppColors.accent,
      targetCount: 35,
    ),
    CityTheme(
      id: 'weird',
      name: '怪東西',
      description: '只有台灣會出現的微荒謬。',
      icon: CupertinoIcons.sparkles,
      color: AppColors.error,
      targetCount: 25,
    ),
  ];

  static CityTheme byId(String id) =>
      all.firstWhere((t) => t.id == id, orElse: () => all.first);

  static List<CityTheme> byIds(List<String> ids) =>
      ids.map(byId).toList();
}
