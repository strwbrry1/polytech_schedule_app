import 'package:schedule_generator/domain/entity/lesson.dart';

class LessonModel extends Lesson {
  final int? id;

  const LessonModel({
    this.id,
    required super.weekNumber,
    required super.dayOfWeek,
    required super.pairNumber,
    required super.group,
    required super.nameOfLesson,
    required super.teacher,
    required super.room,
  });

  factory LessonModel.fromMap(Map<String, dynamic> map) {
    return LessonModel(
      id: map["id"] as int?,
      weekNumber: map["week_number"] as int,
      dayOfWeek: map["day_of_week"] as int,
      pairNumber: map['pair_number'] as int,
      group: map['group_name'] as String,
      nameOfLesson: map['name_of_lesson'] as String,
      teacher: map['teacher'] as String,
      room: map['room'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'week_number': weekNumber,
      'day_of_week': dayOfWeek,
      'pair_number': pairNumber,
      'group_name': group,
      'name_of_lesson': nameOfLesson,
      'teacher': teacher,
      'room': room,
    };
  }

  factory LessonModel.fromJson(
    Map<String, dynamic> json, {
    required int weekNumber,
    required int dayOfWeek,
    required int pairNumber,
  }) {
    return LessonModel(
      weekNumber: weekNumber,
      dayOfWeek: dayOfWeek,
      pairNumber: pairNumber,
      group: json['group'] as String? ?? '',
      nameOfLesson: json['nameOfLesson'] as String? ?? '',
      teacher: json['teacher'] as String? ?? '',
      room: json['room'] as String? ?? '',
    );
  }
}
