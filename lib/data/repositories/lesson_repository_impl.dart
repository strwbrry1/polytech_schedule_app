import 'package:schedule_generator/data/datasources/local/lesson_local_datasource.dart';
import 'package:schedule_generator/data/datasources/remote/lesson_remote_datasource.dart';
import 'package:schedule_generator/data/services/schedule_json_parser.dart';
import 'package:schedule_generator/domain/entity/lesson.dart';
import 'package:schedule_generator/domain/repositories/lesson_repository.dart';

class LessonRepositoryImpl implements LessonRepository {
  final LessonLocalDataSource localDataSource;
  final LessonRemoteDataSource remoteDataSource;

  LessonRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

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

  @override
  Future<List<Lesson>> searchSchedule(String query) async {
    final jsonString = await remoteDataSource.fetchScheduleJson(query);

    final parsed = ScheduleJsonParser.parse(jsonString);
    if (parsed.isEmpty) {
      throw const ScheduleParseException('Сервер вернул пустое расписание');
    }

    await localDataSource.saveLessons(parsed);

    return localDataSource.getLessons();
  }
}
