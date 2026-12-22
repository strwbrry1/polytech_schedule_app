import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:schedule_generator/data/datasources/local/app_settings_local_datasource.dart';
import 'package:schedule_generator/domain/entity/app_settings.dart';

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  final AppSettingsLocalDataSource _dataSource = AppSettingsLocalDataSource();

  @override
  Future<AppSettings> build() {
    return _dataSource.load();
  }

  Future<void> updateServerUrl(String value) async {
    final normalizedUrl = _normalizeServerUrl(value);

    final current = state.requireValue;

    await _dataSource.saveServerUrl(normalizedUrl);

    state = AsyncData(current.copyWith(serverUrl: normalizedUrl));
  }

  Future<void> updateDarkMode(bool enabled) async {
    final current = state.requireValue;

    await _dataSource.saveDarkMode(enabled);

    state = AsyncData(current.copyWith(isDarkMode: enabled));
  }

  String _normalizeServerUrl(String value) {
    final trimmed = value.trim();
    final uri = Uri.tryParse(trimmed);

    if (uri == null ||
        !['http', 'https'].contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException('Некорректный адрес сервера');
    }

    return trimmed.replaceFirst(RegExp(r'/+$'), '');
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
