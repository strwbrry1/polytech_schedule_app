import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_generator/domain/entity/lesson.dart';
import 'package:schedule_generator/presentation/providers/schedule_provider.dart';
import 'package:schedule_generator/presentation/screens/weekly_schedule_screen.dart';
import 'package:schedule_generator/presentation/widgets/lesson_card.dart';

// Создаем фейковый нотификатор, который будет отдавать тестовые данные
class FakeScheduleNotifier extends ScheduleNotifier {
  @override
  Future<List<Lesson>> build() async {
    return [
      const Lesson(
        weekNumber: 11,
        dayOfWeek: 0, // Понедельник
        pairNumber: 1,
        group: 'Тест',
        nameOfLesson: 'лек. Тестовый предмет',
        teacher: 'Тестов Т.Т.',
        room: '101',
      ),
      const Lesson(
        weekNumber: 11,
        dayOfWeek: 0, // Понедельник
        pairNumber: 2,
        group: 'Тест',
        nameOfLesson: 'лаб. Другой предмет',
        teacher: 'Иванов И.И.',
        room: '202',
      ),
    ];
  }
}

void main() {
  testWidgets('Экран расписания отображает карточки и реагирует на клик', (
    tester,
  ) async {
    // 1. Оборачиваем экран в ProviderScope с переопределенным провайдером
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Подменяем реальный провайдер на фейковый
          scheduleProvider.overrideWith(FakeScheduleNotifier.new),
        ],
        child: const MaterialApp(home: WeeklyScheduleScreen()),
      ),
    );

    // Ждем, пока отработает асинхронный провайдер
    await tester.pumpAndSettle();

    // 2. ПРОВЕРКА: Отображается ли вкладка "Пн" (из WeekDays.short)?
    expect(find.text('Пн'), findsOneWidget);

    // 3. ПРОВЕРКА: Отображаются ли карточки занятий (их должно быть 2)?
    expect(find.byType(LessonCard), findsNWidgets(2));

    // 4. ПРОВЕРКА: Есть ли на экране текст из тестовых данных?
    expect(find.text('лек. Тестовый предмет'), findsOneWidget);
    expect(find.text('Тестов Т.Т.'), findsOneWidget);

    // 5. ПРОВЕРКА: Клик по карточке открывает экран деталей
    await tester.tap(
      find.byType(LessonCard).first,
    ); // Тапаем по первой карточке
    await tester.pumpAndSettle(); // Ждем анимацию перехода

    // На экране деталей должен быть заголовок "Занятие" (из AppBar)
    expect(find.text('Занятие'), findsOneWidget);
    expect(find.text('101'), findsOneWidget); // Аудитория из первой карточки
  });
}
