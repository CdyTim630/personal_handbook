import '../models/city_theme.dart';

abstract class ThemeRepository {
  Future<List<CityTheme>> all();
  Future<CityTheme?> byId(String id);
  Future<List<CityTheme>> byIds(List<String> ids);
}
