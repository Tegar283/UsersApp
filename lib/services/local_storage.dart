import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static const String favoriteIdsKey = 'favorite_ids';
  static const String darkModeKey = 'dark_mode';

  // FAVORITES

  static Future<void> saveFavoriteIds(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      favoriteIdsKey,
      ids.map((id) => id.toString()).toList(),
    );
  }

  static Future<List<int>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();

    final ids = prefs.getStringList(favoriteIdsKey) ?? [];

    return ids.map((id) => int.tryParse(id)).whereType<int>().toList();
  }

  static Future<void> clearFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(favoriteIdsKey);
  }

  // THEME

  static Future<void> saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(darkModeKey, value);
  }

  static Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(darkModeKey) ?? false;
  }
}
