import 'package:schedule_generator/data/datasources/local/lesson_local_datasource.dart';
import 'package:schedule_generator/data/services/schedule_json_parser.dart';
import 'package:schedule_generator/domain/entity/lesson.dart';
import 'package:schedule_generator/domain/repositories/lesson_repository.dart';

class LessonRepositoryImpl implements LessonRepository {
  final LessonLocalDataSource localDataSource;

  LessonRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Lesson>> getLessons() {
    return localDataSource.getLessons();
  }

  @override
  Future<List<Lesson>> importJson(String jsonString) async {
    final parsed = ScheduleJsonParser.parse(jsonString);
    if (parsed.isEmpty) {
      throw const ScheduleParseException('в файле нет ни одного занятия');
    }

    await localDataSource.saveLessons(parsed);
    return localDataSource.getLessons();
  }
}
