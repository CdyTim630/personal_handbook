import 'package:latlong2/latlong.dart';
import '../../domain/models/city_fragment.dart';

class MockFragments {
  static const _imgRainyArcade =
      'https://images.unsplash.com/photo-1519331379826-f10be5486c6f?w=900&q=80';
  static const _imgOldSign =
      'https://images.unsplash.com/photo-1542979519-1d6f7e63d8e9?w=900&q=80';
  static const _imgBreakfast =
      'https://images.unsplash.com/photo-1592417817098-8fd3d9eb14a5?w=900&q=80';
  static const _imgAlley =
      'https://images.unsplash.com/photo-1525441902635-72fd34a72253?w=900&q=80';
  static const _imgMetro =
      'https://images.unsplash.com/photo-1570168007204-dfb528c6958f?w=900&q=80';
  static const _imgMarket =
      'https://images.unsplash.com/photo-1588492069485-d05b56b2831d?w=900&q=80';
  static const _imgCat =
      'https://images.unsplash.com/photo-1574144611937-0df059b5ef3e?w=900&q=80';
  static const _imgRiver =
      'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=900&q=80';
  static const _imgNight =
      'https://images.unsplash.com/photo-1551415923-a2297c7fda79?w=900&q=80';
  static const _imgCafe =
      'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=900&q=80';

  static final List<CityFragment> all = [
    CityFragment(
      id: 'f1',
      userId: 'u_me',
      userDisplayName: '我',
      title: '雨天騎樓',
      description: '本來只是躲雨，結果看到一整排人在騎樓下等雨停，突然覺得大家都被城市暫時收留了。',
      type: FragmentType.photo,
      imageUrl: _imgRainyArcade,
      location: const LatLng(25.0524, 121.5210),
      address: '中山區南京西路一段',
      district: '中山區',
      themeIds: const ['rainy_taipei', 'arcade'],
      taskId: 't4',
      visibility: FragmentVisibility.public,
      rarity: FragmentRarity.uncommon,
      createdAt: DateTime(2026, 5, 8, 18, 32),
      reactions: const {'我懂': 12, '太台北': 7, '想去': 3},
    ),
    CityFragment(
      id: 'f2',
      userId: 'u_anna',
      userDisplayName: '小安',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&q=80',
      title: '萬華青草店招牌',
      description: '這個招牌大概比我爸還老。寫法是右往左讀，紅綠配色非常 80 年代。',
      type: FragmentType.photo,
      imageUrl: _imgOldSign,
      location: const LatLng(25.0375, 121.4995),
      address: '萬華區廣州街',
      district: '萬華區',
      themeIds: const ['old_signboard', 'alley'],
      taskId: 't1',
      rarity: FragmentRarity.rare,
      createdAt: DateTime(2026, 5, 9, 9, 12),
      reactions: const {'太台北': 22, '我懂': 8, '想去': 5},
    ),
    CityFragment(
      id: 'f3',
      userId: 'u_kai',
      userDisplayName: 'Kai',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&q=80',
      title: '中山站二樓老理髮廳',
      description: '招牌寫的是「美髮」兩個字加一個轉燈，已經三十年沒換過了。',
      type: FragmentType.photo,
      imageUrl: _imgAlley,
      location: const LatLng(25.0526, 121.5202),
      address: '中山區中山北路一段',
      district: '中山區',
      themeIds: const ['old_signboard'],
      rarity: FragmentRarity.uncommon,
      createdAt: DateTime(2026, 5, 8, 14, 22),
      reactions: const {'太台北': 14, '想去': 9, '我懂': 4},
    ),
    CityFragment(
      id: 'f4',
      userId: 'u_lin',
      userDisplayName: '林子',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200&q=80',
      title: '永和早餐店的蒸氣',
      description: '6:42 的早餐店，蛋餅煎得剛剛好，蒸氣讓窗戶整個糊掉。今天打算好好上班。',
      type: FragmentType.photo,
      imageUrl: _imgBreakfast,
      location: const LatLng(25.0078, 121.5152),
      address: '中正區羅斯福路三段',
      district: '中正區',
      themeIds: const ['breakfast'],
      taskId: 't3',
      rarity: FragmentRarity.common,
      createdAt: DateTime(2026, 5, 9, 6, 42),
      reactions: const {'我懂': 18, '想去': 11, '太台北': 6},
    ),
    CityFragment(
      id: 'f5',
      userId: 'u_anna',
      userDisplayName: '小安',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&q=80',
      title: '深夜便利商店',
      description: '凌晨 1:08，全聯關了，7-11 的招牌變成這條街唯一還亮著的東西。',
      type: FragmentType.photo,
      imageUrl: _imgNight,
      location: const LatLng(25.0339, 121.5645),
      address: '大安區忠孝東路四段',
      district: '大安區',
      themeIds: const ['late_night'],
      taskId: 't11',
      rarity: FragmentRarity.uncommon,
      createdAt: DateTime(2026, 5, 8, 1, 8),
      reactions: const {'我懂': 25, '太台北': 15},
    ),
    CityFragment(
      id: 'f6',
      userId: 'u_yuki',
      userDisplayName: '由紀',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200&q=80',
      title: '永康街的橘貓',
      description: '蹲下來看牠十秒，牠看了我兩秒，然後繼續睡。我覺得我們算朋友了。',
      type: FragmentType.photo,
      imageUrl: _imgCat,
      location: const LatLng(25.0330, 121.5298),
      address: '大安區永康街',
      district: '大安區',
      themeIds: const ['street_cat', 'alley'],
      taskId: 't10',
      rarity: FragmentRarity.rare,
      createdAt: DateTime(2026, 5, 7, 16, 45),
      reactions: const {'好溫柔': 31, '想去': 14, '我懂': 8},
    ),
    CityFragment(
      id: 'f7',
      userId: 'u_kai',
      userDisplayName: 'Kai',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&q=80',
      title: '南機場夜市的剁肉聲',
      description: '聲音收藏。剁雞肉的節奏比我心跳還規律，老闆娘喊「來唷～」的尾音上揚。',
      type: FragmentType.audio,
      imageUrl: _imgMarket,
      location: const LatLng(25.0298, 121.5067),
      address: '中正區中華路二段',
      district: '中正區',
      themeIds: const ['market'],
      taskId: 't6',
      rarity: FragmentRarity.uncommon,
      createdAt: DateTime(2026, 5, 6, 19, 30),
      reactions: const {'太台北': 19, '想去': 12, '我懂': 5},
    ),
    CityFragment(
      id: 'f8',
      userId: 'u_me',
      userDisplayName: '我',
      title: '基隆河堤的黃昏',
      description: '18:14。天空是 #E79B64，河面是 #8EA7B8。我什麼都沒做，只是坐了 20 分鐘。',
      type: FragmentType.photo,
      imageUrl: _imgRiver,
      location: const LatLng(25.0668, 121.5470),
      address: '中山區基隆河左岸',
      district: '中山區',
      themeIds: const ['riverside'],
      taskId: 't9',
      visibility: FragmentVisibility.public,
      rarity: FragmentRarity.uncommon,
      createdAt: DateTime(2026, 5, 5, 18, 14),
      reactions: const {'好溫柔': 22, '想去': 18, '太台北': 4},
    ),
    CityFragment(
      id: 'f9',
      userId: 'u_lin',
      userDisplayName: '林子',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200&q=80',
      title: '中山站 4 號出口',
      description: '從沒在這站下車過，今天試了。一出來就是書店、咖啡、唱片行。我覺得我搬家了。',
      type: FragmentType.photo,
      imageUrl: _imgMetro,
      location: const LatLng(25.0526, 121.5202),
      address: '中山區南京西路',
      district: '中山區',
      themeIds: const ['metro'],
      taskId: 't5',
      rarity: FragmentRarity.common,
      createdAt: DateTime(2026, 5, 4, 14, 8),
      reactions: const {'想去': 16, '我懂': 9},
    ),
    CityFragment(
      id: 'f10',
      userId: 'u_yuki',
      userDisplayName: '由紀',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200&q=80',
      title: '溫州街的小咖啡店',
      description: '只有 6 個座位，老闆每次手沖都會問「今天想喝深一點還是淺一點？」',
      type: FragmentType.photo,
      imageUrl: _imgCafe,
      location: const LatLng(25.0220, 121.5345),
      address: '大安區溫州街',
      district: '大安區',
      themeIds: const ['cafe', 'alley'],
      taskId: 't15',
      rarity: FragmentRarity.rare,
      createdAt: DateTime(2026, 5, 3, 11, 20),
      reactions: const {'想去': 28, '好溫柔': 14, '我懂': 6},
    ),
  ];

  static List<CityFragment> mine() =>
      all.where((f) => f.userId == 'u_me').toList();

  static List<CityFragment> friendsFeed() =>
      all.where((f) => f.userId != 'u_me').toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  static List<CityFragment> byTheme(String themeId) =>
      all.where((f) => f.themeIds.contains(themeId)).toList();

  static CityFragment byId(String id) =>
      all.firstWhere((f) => f.id == id, orElse: () => all.first);
}
