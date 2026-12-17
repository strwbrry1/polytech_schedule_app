import 'package:shared_preferences/shared_preferences.dart';
import 'package:schedule_generator/domain/entity/app_settings.dart';

class AppSettingsLocalDataSource {
  static const String _serverUrlKey = 'server_url';
  static const String _darkModeKey = 'is_dark_mode';

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();

    return AppSettings(
      serverUrl: prefs.getString(_serverUrlKey) ?? AppSettings.defaultServerUrl,
      isDarkMode: prefs.getBool(_darkModeKey) ?? false,
    );
  }

  Future<void> saveServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_serverUrlKey, url);
  }

  Future<void> saveDarkMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, enabled);
  }
}
