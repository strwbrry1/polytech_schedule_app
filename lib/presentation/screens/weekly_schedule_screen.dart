import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/schedule_provider.dart';
import '../widgets/lesson_card.dart';
import '../../domain/entity/lesson.dart';

class WeeklyScheduleScreen extends ConsumerWidget {
  WeeklyScheduleScreen({super.key});

  // Названия дней недели для заголовков вкладок
  final List<String> daysOfWeek = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Слушаем наш провайдер
    final scheduleAsync = ref.watch(scheduleProvider);

    return DefaultTabController(
      length: 7, // 7 дней в неделе
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Расписание'),
          bottom: TabBar(
            isScrollable: true, // Позволяет скроллить вкладки на узких экранах
            tabs: daysOfWeek.map((day) => Tab(text: day)).toList(),
          ),
        ),
        // .when() автоматически обрабатывает состояния загрузки, ошибки и успеха
        body: scheduleAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Ошибка: $error')),
          data: (lessons) {
            return TabBarView(
              children: List.generate(7, (index) {
                // В вашем JSON день 0 - это Понедельник, поэтому index совпадает с dayOfWeek
                return _buildDaySchedule(lessons, index);
              }),
            );
          },
        ),
      ),
    );
  }

  // Вспомогательный метод для фильтрации и отрисовки списка на день
  Widget _buildDaySchedule(List<Lesson> allLessons, int dayIndex) {
    // 1. Фильтруем занятия по дню недели
    final dayLessons = allLessons
        .where((l) => l.dayOfWeek == dayIndex)
        .toList();

    // 2. Сортируем по номеру пары
    dayLessons.sort((a, b) => a.pairNumber.compareTo(b.pairNumber));

    // Если пар нет - показываем заглушку
    if (dayLessons.isEmpty) {
      return const Center(
        child: Text('В этот день пар нет 🎉', style: TextStyle(fontSize: 18)),
      );
    }

    // 3. Отрисовываем список
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      itemCount: dayLessons.length,
      itemBuilder: (context, index) {
        final lesson = dayLessons[index];
        // Используем наш фабричный метод!
        return LessonCard.fromData(lesson);
      },
    );
  }
}
