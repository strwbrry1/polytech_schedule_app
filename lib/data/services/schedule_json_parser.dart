import 'dart:convert';

import 'package:schedule_generator/data/models/lesson_model.dart';

/// JSON разобран не в ту структуру, которую отдаёт time.ulstu.ru.
class ScheduleParseException implements Exception {
  final String message;

  const ScheduleParseException(this.message);

  @override
  String toString() => 'Не удалось разобрать JSON расписания: $message';
}

/// Разбирает текст ответа time.ulstu.ru в список занятий.
class ScheduleJsonParser {
  const ScheduleJsonParser._();

  static List<LessonModel> parse(String jsonString) {
    final Object? root;
    try {
      root = jsonDecode(jsonString);
    } on FormatException catch (error) {
      throw ScheduleParseException('некорректный JSON (${error.message})');
    }

    if (root is! Map) {
      throw const ScheduleParseException('корень должен быть объектом');
    }

    final response = root['response'];
    if (response is! Map) {
      throw const ScheduleParseException('нет объекта response');
    }

    final weeks = response['weeks'];
    if (weeks is! Map) {
      throw const ScheduleParseException('нет объекта response.weeks');
    }

    final lessons = <LessonModel>[];

    for (final weekEntry in weeks.entries) {
      final weekNumber = int.tryParse(weekEntry.key.toString());
      if (weekNumber == null) {
        throw ScheduleParseException(
          'номер недели «${weekEntry.key}» не является числом',
        );
      }

      final weekData = weekEntry.value;
      if (weekData is! Map) {
        throw ScheduleParseException('неделя $weekNumber должна быть объектом');
      }

      final days = weekData['days'];
      if (days is! List) {
        throw ScheduleParseException('у недели $weekNumber нет массива days');
      }

      for (final dayData in days) {
        if (dayData is! Map) {
          throw const ScheduleParseException('день должен быть объектом');
        }

        final dayOfWeek = dayData['day'];
        if (dayOfWeek is! int) {
          throw const ScheduleParseException('поле day должно быть числом');
        }

        final slots = dayData['lessons'];
        if (slots is! List) {
          throw ScheduleParseException('у дня $dayOfWeek нет массива lessons');
        }

        // Индекс слота — это номер пары, даже если слот пустой [].
        // Пустые слоты не создают записей, но сдвигают номер следующих.
        for (var pairIndex = 0; pairIndex < slots.length; pairIndex++) {
          final slot = slots[pairIndex];
          if (slot is! List) {
            throw ScheduleParseException(
              'слот пары ${pairIndex + 1} должен быть массивом',
            );
          }

          for (final item in slot) {
            if (item is! Map) {
              throw const ScheduleParseException(
                'занятие должно быть объектом',
              );
            }

            lessons.add(
              LessonModel.fromJson(
                Map<String, dynamic>.from(item),
                weekNumber: weekNumber,
                dayOfWeek: dayOfWeek,
                pairNumber: pairIndex + 1,
              ),
            );
          }
        }
      }
    }

    return lessons;
  }
}
