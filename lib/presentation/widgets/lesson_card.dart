import 'package:flutter/material.dart';
import 'package:schedule_generator/core/constants/pair_times.dart';
import 'package:schedule_generator/domain/entity/lesson.dart';

class LessonCard extends StatelessWidget {
  final int pairNumber;
  final String nameOfLesson;
  final String teacher;
  final String room;
  Map<String, String> get currentPairTime {
    final index = pairNumber; // Или pairNumber - 1
    if (index >= 0 && index < PairTimes.times.length) {
      return PairTimes.times[index];
    }
    return {'start': '--:--', 'end': '--:--'};
  }

  const LessonCard({
    super.key,
    required this.pairNumber,
    required this.nameOfLesson,
    required this.teacher,
    required this.room,
  });

  factory LessonCard.fromData(Lesson lesson) {
    return LessonCard(
      pairNumber: lesson.pairNumber,
      nameOfLesson: lesson.nameOfLesson,
      teacher: lesson.teacher,
      room: lesson.room,
    );
  }

  Color _getCardColor(BuildContext context) {
    final text = nameOfLesson.toLowerCase();
    if (text.contains('лек.')) {
      return Theme.of(context).colorScheme.primaryContainer; // Цвет для лекций
    } else if (text.contains('лаб.')) {
      return Theme.of(context).colorScheme.tertiaryContainer; // Цвет для лаб
    } else if (text.contains('пр.')) {
      return Theme.of(
        context,
      ).colorScheme.secondaryContainer; // Цвет для практик
    }
    return Theme.of(context).colorScheme.surfaceVariant; // По умолчанию
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time = currentPairTime;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      elevation: 2,
      color: _getCardColor(context), // Динамический цвет
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Левая колонка: Время и номер пары
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${time['start']}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${time['end']}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16), // Отступ между временем и инфо
            // Правая колонка: Данные занятия
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nameOfLesson,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.person, size: 16, color: theme.hintColor),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          teacher,
                          style: theme.textTheme.bodyMedium,
                          overflow: TextOverflow
                              .ellipsis, // Чтобы длинные имена не ломали верстку
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.room, size: 16, color: theme.hintColor),
                      const SizedBox(width: 4),
                      Text('Ауд. $room', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
