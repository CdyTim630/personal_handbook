import 'package:latlong2/latlong.dart';

import '../../domain/models/city_fragment.dart';
import '../../domain/repositories/fragment_repository.dart';
import '../mock/mock_fragments.dart';

class MockFragmentRepository implements FragmentRepository {
  final List<CityFragment> _items = [...MockFragments.all];
  int _idSeed = 1000;

  @override
  Future<List<CityFragment>> all() async => List.unmodifiable(_items);

  @override
  Future<List<CityFragment>> mine() async =>
      _items.where((f) => f.userId == 'u_me').toList();

  @override
  Future<List<CityFragment>> friendsFeed() async {
    final list = _items.where((f) => f.userId != 'u_me').toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<CityFragment>> byTheme(String themeId) async =>
      _items.where((f) => f.themeIds.contains(themeId)).toList();

  @override
  Future<List<CityFragment>> byDistrict(String district) async =>
      _items.where((f) => f.district == district).toList();

  @override
  Future<CityFragment?> byId(String id) async {
    try {
      return _items.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<CityFragment> create({
    required String title,
    required String description,
    required FragmentType type,
    String? imageUrl,
    String? address,
    required String district,
    required List<String> themeIds,
    String? taskId,
    FragmentVisibility visibility = FragmentVisibility.public,
  }) async {
    final fragment = CityFragment(
      id: 'f_${++_idSeed}',
      userId: 'u_me',
      userDisplayName: '我',
      title: title,
      description: description,
      type: type,
      imageUrl: imageUrl,
      address: address,
      district: district,
      themeIds: themeIds,
      taskId: taskId,
      visibility: visibility,
      rarity: FragmentRarity.common,
      createdAt: DateTime.now(),
      location: const LatLng(25.0478, 121.5318),
    );
    _items.insert(0, fragment);
    return fragment;
  }

  @override
  Future<void> react(String fragmentId, String reaction) async {
    final i = _items.indexWhere((f) => f.id == fragmentId);
    if (i == -1) return;
    final f = _items[i];
    final updated = Map<String, int>.from(f.reactions);
    updated[reaction] = (updated[reaction] ?? 0) + 1;
    _items[i] = CityFragment(
      id: f.id,
      userId: f.userId,
      userDisplayName: f.userDisplayName,
      userAvatarUrl: f.userAvatarUrl,
      title: f.title,
      description: f.description,
      type: f.type,
      imageUrl: f.imageUrl,
      location: f.location,
      address: f.address,
      district: f.district,
      themeIds: f.themeIds,
      taskId: f.taskId,
      visibility: f.visibility,
      rarity: f.rarity,
      createdAt: f.createdAt,
      reactions: updated,
    );
  }
}
