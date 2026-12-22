import 'package:schedule_generator/domain/entity/lesson.dart';

/// Расписание, которое приложение уже сохранило у себя.
abstract class LessonRepository {
  /// Все занятия из SQLite, по неделе, дню и номеру пары.
  Future<List<Lesson>> getLessons();

  /// Разобрать JSON-строку, заменить таблицу и вернуть чтение из базы.
  Future<List<Lesson>> importJson(String jsonString);

  /// Поиск на удаленном сервере.
  Future<List<Lesson>> searchSchedule(String query);
}
