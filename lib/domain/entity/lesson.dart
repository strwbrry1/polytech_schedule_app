class Lesson {
  final int weekNumber;
  final int dayOfWeek;

  /// Номер пары с 1. В JSON это индекс в массиве `lessons` + 1
  final int pairNumber;
  final String group;
  final String nameOfLesson;
  final String teacher;
  final String room;

  const Lesson({
    required this.weekNumber,
    required this.dayOfWeek,
    required this.pairNumber,
    required this.group,
    required this.nameOfLesson,
    required this.teacher,
    required this.room,
  });

  // Метод для обновления сущности
  Lesson copyWith({
    int? weekNumber,
    int? dayOfWeek,
    int? pairNumber,
    String? group,
    String? nameOfLesson,
    String? teacher,
    String? room,
  }) {
    return Lesson(
      weekNumber: weekNumber ?? this.weekNumber,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      pairNumber: pairNumber ?? this.pairNumber,
      group: group ?? this.group,
      nameOfLesson: nameOfLesson ?? this.nameOfLesson,
      teacher: teacher ?? this.teacher,
      room: room ?? this.room,
    );
  }
}
