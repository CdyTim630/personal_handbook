import '../../domain/models/city_theme.dart';
import '../../domain/repositories/theme_repository.dart';
import '../mock/mock_themes.dart';

class MockThemeRepository implements ThemeRepository {
  @override
  Future<List<CityTheme>> all() async => MockThemes.all;

  @override
  Future<CityTheme?> byId(String id) async {
    try {
      return MockThemes.all.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<CityTheme>> byIds(List<String> ids) async =>
      ids.map(MockThemes.byId).toList();
}
