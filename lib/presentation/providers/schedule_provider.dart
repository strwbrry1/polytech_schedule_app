import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:schedule_generator/domain/entity/lesson.dart';

final scheduleProvider = FutureProvider<List<Lesson>>((ref) async {
  // Временная заглушка для проверки UI
  return [
    Lesson(
      weekNumber: 1,
      dayOfWeek: 0,
      pairNumber: 1,
      group: 'ПИбд-43',
      nameOfLesson: 'лек. Математика',
      teacher: 'Иванов И.И.',
      room: '301',
    ),
    Lesson(
      weekNumber: 1,
      dayOfWeek: 0,
      pairNumber: 2,
      group: 'ПИбд-43',
      nameOfLesson: 'лаб. Программирование',
      teacher: 'Петров П.П.',
      room: '404',
    ),
    Lesson(
      weekNumber: 1,
      dayOfWeek: 2,
      pairNumber: 1,
      group: 'ПИбд-43',
      nameOfLesson: 'пр. Физика',
      teacher: 'Сидоров С.С.',
      room: 'Лаб',
    ),
  ];
});
