import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:schedule_generator/core/constants/schedule_assets.dart';
import 'package:schedule_generator/data/datasources/local/lesson_local_datasource.dart';
import 'package:schedule_generator/data/datasources/remote/lesson_remote_datasource.dart';
import 'package:schedule_generator/data/repositories/lesson_repository_impl.dart';
import 'package:schedule_generator/domain/entity/lesson.dart';
import 'package:schedule_generator/domain/repositories/lesson_repository.dart';
import 'package:schedule_generator/presentation/providers/settings_provider.dart';

final lessonLocalDataSourceProvider = Provider<LessonLocalDataSource>((ref) {
  final local = LessonLocalDataSource();

  ref.onDispose(() {
    local.close();
  });

  return local;
});

final lessonRepositoryProvider = Provider<LessonRepository>((ref) {
  final settings = ref.watch(settingsProvider).requireValue;
  final local = ref.watch(lessonLocalDataSourceProvider);

  final remote = LessonRemoteDataSource(baseUrl: settings.serverUrl);

  return LessonRepositoryImpl(localDataSource: local, remoteDataSource: remote);
});

/// Занятия, которые экран читает из SQLite.
///
/// Первый запуск: база пустая, поэтому asset читается в строку, парсится
/// и записывается. Следующие запуски идут в базу и файл больше не трогают.
/// Кнопка обновления на экране вызывает [ScheduleNotifier.reloadFromAsset]
/// и снова перезаписывает таблицу из того же JSON.
class ScheduleNotifier extends AsyncNotifier<List<Lesson>> {
  @override
  Future<List<Lesson>> build() {
    return _readCachedOrImport();
  }

  Future<void> search(String query) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(lessonRepositoryProvider);
      return repository.searchSchedule(query);
    });
  }

  Future<void> reloadFromAsset() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_importFromAsset);
  }

  Future<List<Lesson>> _readCachedOrImport() async {
    final repository = ref.read(lessonRepositoryProvider);
    final cached = await repository.getLessons();
    if (cached.isNotEmpty) return cached;
    return _importFromAsset();
  }

  Future<List<Lesson>> _importFromAsset() async {
    final repository = ref.read(lessonRepositoryProvider);
    final jsonString = await rootBundle.loadString(ScheduleAssets.sampleJson);
    return repository.importJson(jsonString);
  }
}

final scheduleProvider = AsyncNotifierProvider<ScheduleNotifier, List<Lesson>>(
  ScheduleNotifier.new,
);
