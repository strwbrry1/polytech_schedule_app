class AppSettings {
  static const String defaultServerUrl = 'http://192.168.1.198:5000/api';

  final String serverUrl;
  final bool isDarkMode;

  const AppSettings({
    this.serverUrl = defaultServerUrl,
    this.isDarkMode = false,
  });

  AppSettings copyWith({String? serverUrl, bool? isDarkMode}) {
    return AppSettings(
      serverUrl: serverUrl ?? this.serverUrl,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}
