import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:schedule_generator/core/constants/schedule_assets.dart';
import 'package:schedule_generator/data/datasources/local/lesson_local_datasource.dart';
import 'package:schedule_generator/data/datasources/remote/lesson_remote_datasource.dart';
import 'package:schedule_generator/data/repositories/lesson_repository_impl.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'asset записывается в SQLite, экранные данные читаются из базы',
    () async {
      final directory = await Directory.systemTemp.createTemp('schedule_db');
      final databasePath = p.join(directory.path, 'schedule.db');
      final local = LessonLocalDataSource(databasePath: databasePath);
      final remote = LessonRemoteDataSource();
      final repository = LessonRepositoryImpl(
        localDataSource: local,
        remoteDataSource: remote,
      );

      final jsonString = await rootBundle.loadString(ScheduleAssets.sampleJson);
      final stored = await repository.importJson(jsonString);
      final readAgain = await repository.getLessons();

      expect(stored, isNotEmpty);
      expect(readAgain, hasLength(stored.length));
      expect(
        readAgain.map((lesson) => lesson.pairNumber),
        everyElement(inInclusiveRange(1, 8)),
      );
      expect(readAgain.map((lesson) => lesson.weekNumber).toSet(), {11, 12});

      final monday = readAgain.where(
        (lesson) => lesson.weekNumber == 11 && lesson.dayOfWeek == 0,
      );
      expect(monday.map((lesson) => lesson.pairNumber), [1, 2, 3]);

      await local.close();
      await directory.delete(recursive: true);
    },
  );
}
