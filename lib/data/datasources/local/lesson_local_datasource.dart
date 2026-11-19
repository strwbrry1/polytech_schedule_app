import 'package:path/path.dart';
import 'package:schedule_generator/data/models/lesson_model.dart';
import 'package:sqflite/sqflite.dart';

class LessonLocalDatasource {
  static const String _dbName = 'schedule.db';
  static const String _tableName = 'lessons';
  static const int _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Вызывается один раз при первом создании файла базы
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

  // Вызывается, когда вы поднимаете версию БД (_dbVersion).
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Пример на будущее:
    // if (oldVersion < 2) {
    //   await db.execute('ALTER TABLE $_tableName ADD COLUMN note TEXT');
    // }
  }

  /// Сохранить список занятий. Использует batch для скорости
  /// и предварительно очищает таблицу, чтобы не дублировать данные.
  Future<void> saveLessons(List<LessonModel> lessons) async {
    final db = await database;
    final batch = db.batch();

    // Полная перезапись: проще и надёжнее, чем вычислять diff
    batch.delete(_tableName);

    for (final lesson in lessons) {
      batch.insert(
        _tableName,
        lesson.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Получить все занятия из БД
  Future<List<LessonModel>> getLessons() async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      orderBy: 'week_number, day_of_week, pair_number',
    );

    return maps.map((map) => LessonModel.fromMap(map)).toList();
  }

  /// Получить занятия конкретной недели
  Future<List<LessonModel>> getLessonsByWeek(int weekNumber) async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      where: 'week_number = ?',
      whereArgs: [weekNumber],
      orderBy: 'day_of_week, pair_number',
    );

    return maps.map((map) => LessonModel.fromMap(map)).toList();
  }

  /// Удалить всё расписание (например, при выходе из аккаунта)
  Future<void> clearLessons() async {
    final db = await database;
    await db.delete(_tableName);
  }

  /// Закрыть соединение с БД (вызывать, например, при dispose)
  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}
