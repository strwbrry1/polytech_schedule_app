import 'package:flutter/material.dart';
import 'package:schedule_generator/core/constants/pair_times.dart';
import 'package:schedule_generator/core/constants/week_days.dart';
import 'package:schedule_generator/domain/entity/lesson.dart';
import 'package:schedule_generator/presentation/lesson_format.dart';

class LessonDetailsScreen extends StatelessWidget {
  final Lesson lesson;

  const LessonDetailsScreen({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final kind = lessonKindOf(lesson.nameOfLesson);
    final slot = PairTimes.byNumber(lesson.pairNumber);

    return Scaffold(
      appBar: AppBar(title: const Text('Занятие')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: lessonKindColor(context, kind),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lessonKindLabel(kind),
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lesson.nameOfLesson,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${lesson.pairNumber} пара',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    slot == null
                        ? 'Для этой пары нет времени в сетке'
                        : slot.range,
                    style: theme.textTheme.titleMedium,
                  ),
                  // const SizedBox(height: 8),
                  // Text(
                  //   'Начало и конец берутся из сетки времени в приложении. '
                  //   'В JSON time.ulstu.ru есть только номер слота, времени там нет.',
                  //   style: theme.textTheme.bodySmall?.copyWith(
                  //     color: theme.colorScheme.onSurfaceVariant,
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _InfoTile(
            icon: Icons.calendar_today,
            label: 'День и неделя',
            value:
                '${WeekDays.fullName(lesson.dayOfWeek)}, ${lesson.weekNumber} неделя',
          ),
          _InfoTile(
            icon: Icons.schedule,
            label: 'Пара по счёту',
            value: slot == null
                ? '${lesson.pairNumber}'
                : '${slot.number} из ${PairTimes.slots.length} · ${slot.start}–${slot.end}',
          ),
          _InfoTile(
            icon: Icons.person,
            label: 'Преподаватель',
            value: lesson.teacher,
          ),
          _InfoTile(icon: Icons.room, label: 'Аудитория', value: lesson.room),
          _InfoTile(icon: Icons.group, label: 'Группа', value: lesson.group),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label, style: theme.textTheme.labelMedium),
      subtitle: Text(value, style: theme.textTheme.titleMedium),
    );
  }
}
