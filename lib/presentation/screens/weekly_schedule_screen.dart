import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:schedule_generator/core/constants/week_days.dart';
import 'package:schedule_generator/domain/entity/lesson.dart';
import 'package:schedule_generator/presentation/providers/schedule_provider.dart';
import 'package:schedule_generator/presentation/screens/lesson_details_screen.dart';
import 'package:schedule_generator/presentation/screens/settings_screen.dart';
import 'package:schedule_generator/presentation/widgets/lesson_card.dart';
import 'package:schedule_generator/data/exceptions/schedule_api_exception.dart';
import 'package:schedule_generator/data/services/schedule_json_parser.dart';

class WeeklyScheduleScreen extends ConsumerStatefulWidget {
  const WeeklyScheduleScreen({super.key});

  @override
  ConsumerState<WeeklyScheduleScreen> createState() =>
      _WeeklyScheduleScreenState();
}

class _WeeklyScheduleScreenState extends ConsumerState<WeeklyScheduleScreen> {
  /// Номер учебной недели из JSON
  int? _selectedWeek;
  String? _lastSearchQuery;

  @override
  Widget build(BuildContext context) {
    final scheduleAsync = ref.watch(scheduleProvider);
    final lessons = scheduleAsync.asData?.value ?? const <Lesson>[];
    final weeks = lessons.map((lesson) => lesson.weekNumber).toSet().toList()
      ..sort();
    final activeWeek = _activeWeek(weeks);
    final weekLessons = activeWeek == null
        ? const <Lesson>[]
        : lessons.where((lesson) => lesson.weekNumber == activeWeek).toList();

    return DefaultTabController(
      length: WeekDays.short.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Расписание'),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () async {
                // Открываем диалоговое окно для ввода
                final query = await showDialog<String>(
                  context: context,
                  builder: (context) {
                    String input = '';
                    return AlertDialog(
                      title: const Text('Поиск расписания'),
                      content: TextField(
                        autofocus: true,
                        decoration: const InputDecoration(
                          hintText: 'Группа или преподаватель',
                        ),
                        onChanged: (value) => input = value,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Отмена'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, input),
                          child: const Text('Найти'),
                        ),
                      ],
                    );
                  },
                );

                if (query != null && query.trim().isNotEmpty) {
                  _lastSearchQuery = query.trim();

                  ref.read(scheduleProvider.notifier).search(_lastSearchQuery!);
                }
              },
            ),
            IconButton(
              tooltip: 'Снова прочитать JSON и перезаписать базу',
              onPressed: scheduleAsync.isLoading
                  ? null
                  : () => ref.read(scheduleProvider.notifier).reloadFromAsset(),
              icon: const Icon(Icons.refresh),
            ),
            IconButton(
              tooltip: 'Настройки',
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SettingsScreen(),
                  ),
                );
              },
            ),
          ],
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(weeks.isEmpty ? 48 : 96),
            child: Column(
              children: [
                if (weeks.isNotEmpty)
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: weeks.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final week = weeks[index];
                        return ChoiceChip(
                          label: Text('$week неделя'),
                          selected: week == activeWeek,
                          onSelected: (_) {
                            setState(() => _selectedWeek = week);
                          },
                        );
                      },
                    ),
                  ),
                TabBar(
                  isScrollable: true,
                  tabs: [for (final day in WeekDays.short) Tab(text: day)],
                ),
              ],
            ),
          ),
        ),
        body: scheduleAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _ScheduleError(
            message: getScheduleErrorMessage(error),
            onRetry: () {
              final query = _lastSearchQuery;

              if (query != null) {
                ref.read(scheduleProvider.notifier).search(query);
              } else {
                ref.read(scheduleProvider.notifier).reloadFromAsset();
              }
            },
          ),
          data: (_) => TabBarView(
            children: [
              for (var day = 0; day < WeekDays.short.length; day++)
                _DaySchedule(
                  lessons: weekLessons,
                  dayIndex: day,
                  onOpen: (lesson) {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => LessonDetailsScreen(lesson: lesson),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  int? _activeWeek(List<int> weeks) {
    if (weeks.isEmpty) return null;
    final selected = _selectedWeek;
    if (selected != null && weeks.contains(selected)) return selected;
    return weeks.first;
  }
}

class _DaySchedule extends StatelessWidget {
  final List<Lesson> lessons;
  final int dayIndex;
  final ValueChanged<Lesson> onOpen;

  const _DaySchedule({
    required this.lessons,
    required this.dayIndex,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final dayLessons = lessons
        .where((lesson) => lesson.dayOfWeek == dayIndex)
        .toList();
    dayLessons.sort((a, b) {
      final byPair = a.pairNumber.compareTo(b.pairNumber);
      if (byPair != 0) return byPair;
      return a.nameOfLesson.compareTo(b.nameOfLesson);
    });

    if (dayLessons.isEmpty) {
      return const Center(
        child: Text('В этот день пар нет', style: TextStyle(fontSize: 18)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: dayLessons.length,
      itemBuilder: (context, index) {
        final lesson = dayLessons[index];
        return LessonCard(lesson: lesson, onTap: () => onOpen(lesson));
      },
    );
  }
}

class _ScheduleError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ScheduleError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Повторить')),
          ],
        ),
      ),
    );
  }
}

String getScheduleErrorMessage(Object error) {
  if (error is ScheduleApiException) {
    return error.message;
  }

  if (error is ScheduleParseException) {
    return 'Сервер вернул данные в неправильном формате. '
        'Не удалось обработать расписание.';
  }

  return 'Не удалось загрузить расписание. '
      'Попробуйте ещё раз.';
}
