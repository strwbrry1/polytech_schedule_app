import 'package:path/path.dart';
import 'package:schedule_generator/data/models/lesson_model.dart';
import 'package:sqflite/sqflite.dart';

/// Таблица занятий в `schedule.db`
class LessonLocalDataSource {
  static const String _dbName = 'schedule.db';
  static const String _tableName = 'lessons';
  static const int _dbVersion = 1;

  /// Полный путь к файлу базы. Если не задан, берётся каталог sqflite.
  final String? databasePath;

  LessonLocalDataSource({this.databasePath});

  Database? _database;

  /// Очередь операций. Два одновременных batch на одной базе
  /// могут перемешать DELETE и INSERT.
  Future<void> _pending = Future<void>.value();

  Future<T> _sync<T>(Future<T> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.then((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<Database> _open() async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;

    final path = databasePath ?? join(await getDatabasesPath(), _dbName);
    final database = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    _database = database;
    return database;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        week_number INTEGER NOT NULL,
        day_of_week INTEGER NOT NULL,
        pair_number INTEGER NOT NULL,
        group_name TEXT NOT NULL,
        name_of_lesson TEXT NOT NULL,
        teacher TEXT NOT NULL,
        room TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {}

  /// Полная замена расписания. Старые строки удаляются в той же транзакции,
  /// поэтому при ошибке вставки база не остаётся пустой.
  Future<void> saveLessons(List<LessonModel> lessons) {
    return _sync(() async {
      final db = await _open();
      final batch = db.batch();
      batch.delete(_tableName);

      for (final lesson in lessons) {
        batch.insert(
          _tableName,
          lesson.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);
    });
  }

  Future<List<LessonModel>> getLessons() {
    return _sync(() async {
      final db = await _open();
      final maps = await db.query(
        _tableName,
        orderBy: 'week_number, day_of_week, pair_number',
      );
      return maps.map(LessonModel.fromMap).toList();
    });
  }

  Future<List<LessonModel>> getLessonsByWeek(int weekNumber) {
    return _sync(() async {
      final db = await _open();
      final maps = await db.query(
        _tableName,
        where: 'week_number = ?',
        whereArgs: [weekNumber],
        orderBy: 'day_of_week, pair_number',
      );
      return maps.map(LessonModel.fromMap).toList();
    });
  }

  Future<void> clearLessons() {
    return _sync(() async {
      final db = await _open();
      await db.delete(_tableName);
    });
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}
