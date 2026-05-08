import '../../domain/models/app_user.dart';

class MockUser {
  static const me = AppUser(
    id: 'u_me',
    displayName: '收集中的你',
    avatarUrl:
        'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?w=400&q=80',
    city: '台北',
    bio: '在台北住了八年，最近才開始認真看它。',
    cityPersona: '巷弄觀察者',
    fragmentCount: 28,
    taskCompletedCount: 12,
    badgeCount: 5,
    unlockedDistricts: 7,
    totalDistricts: 12,
    streakDays: 4,
    mostExploredDistricts: ['中山', '大安', '萬華'],
    favoriteThemeIds: ['old_signboard', 'breakfast', 'rainy_taipei'],
  );

  static final badges = <AppBadge>[
    AppBadge(
      id: 'b1',
      name: '第一片碎片',
      description: '收集了你的第一個城市碎片。',
      iconName: 'sparkles',
      earned: true,
      earnedAt: DateTime(2026, 4, 12),
    ),
    AppBadge(
      id: 'b2',
      name: '雨天行者',
      description: '在雨天完成 5 個收藏。',
      iconName: 'cloud_rain',
      earned: true,
      earnedAt: DateTime(2026, 4, 24),
    ),
    AppBadge(
      id: 'b3',
      name: '招牌獵人',
      description: '收集 10 個老招牌。',
      iconName: 'tag',
      earned: true,
      earnedAt: DateTime(2026, 5, 1),
    ),
    AppBadge(
      id: 'b4',
      name: '深夜散步者',
      description: '在 23 點後完成 3 個收藏。',
      iconName: 'moon_stars',
      earned: true,
      earnedAt: DateTime(2026, 5, 4),
    ),
    AppBadge(
      id: 'b5',
      name: '河堤哲學家',
      description: '在河堤累積 5 個收藏。',
      iconName: 'drop',
      earned: true,
      earnedAt: DateTime(2026, 5, 6),
    ),
    AppBadge(
      id: 'b6',
      name: '巷弄專家',
      description: '收集 20 個巷弄碎片。',
      iconName: 'map',
      earned: false,
    ),
    AppBadge(
      id: 'b7',
      name: '市場獵人',
      description: '記錄 5 個市場。',
      iconName: 'bag',
      earned: false,
    ),
    AppBadge(
      id: 'b8',
      name: '台北通勤者',
      description: '在 12 個不同捷運站完成收藏。',
      iconName: 'tram_fill',
      earned: false,
    ),
  ];
}
