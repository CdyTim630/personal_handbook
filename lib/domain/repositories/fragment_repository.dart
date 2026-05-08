import '../models/city_fragment.dart';

abstract class FragmentRepository {
  Future<List<CityFragment>> all();
  Future<List<CityFragment>> mine();
  Future<List<CityFragment>> friendsFeed();
  Future<List<CityFragment>> byTheme(String themeId);
  Future<List<CityFragment>> byDistrict(String district);
  Future<CityFragment?> byId(String id);

  Future<CityFragment> create({
    required String title,
    required String description,
    required FragmentType type,
    String? imageUrl,
    String? address,
    required String district,
    required List<String> themeIds,
    String? taskId,
    FragmentVisibility visibility,
  });

  Future<void> react(String fragmentId, String reaction);
}
