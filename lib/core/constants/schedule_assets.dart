/// Пути к файлам, которые Flutter кладёт в бандл приложения.
///
/// JSON лежит здесь, а не в `lib/`: код из `lib` не читается как файл
/// на устройстве. `rootBundle` отдаёт только то, что перечислено в pubspec.
class ScheduleAssets {
  const ScheduleAssets._();

  static const String sampleJson = 'assets/schedule/sample_schedule.json';
}
