import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_generator/data/services/schedule_json_parser.dart';

void main() {
  test('пустой слот не сдвигает номер следующей пары', () {
    const raw = '''
{
  "response": {
    "weeks": {
      "11": {
        "days": [
          {
            "day": 0,
            "lessons": [
              [],
              [
                {
                  "group": "ПИбд-43",
                  "nameOfLesson": "лек. Математика",
                  "teacher": "Иванов",
                  "room": "301"
                }
              ]
            ]
          }
        ]
      }
    }
  }
}
''';

    final lessons = ScheduleJsonParser.parse(raw);

    expect(lessons, hasLength(1));
    expect(lessons.single.weekNumber, 11);
    expect(lessons.single.dayOfWeek, 0);
    expect(lessons.single.pairNumber, 2);
    expect(lessons.single.nameOfLesson, 'лек. Математика');
  });

  test('несколько занятий в одном слоте получают один номер пары', () {
    const raw = '''
{
  "response": {
    "weeks": {
      "12": {
        "days": [
          {
            "day": 2,
            "lessons": [
              [
                {"group": "А", "nameOfLesson": "лаб. А", "teacher": "А", "room": "1"},
                {"group": "Б", "nameOfLesson": "лаб. Б", "teacher": "Б", "room": "2"}
              ]
            ]
          }
        ]
      }
    }
  }
}
''';

    final lessons = ScheduleJsonParser.parse(raw);

    expect(lessons, hasLength(2));
    expect(lessons.every((lesson) => lesson.pairNumber == 1), isTrue);
    expect(lessons.map((lesson) => lesson.group), ['А', 'Б']);
  });

  test('строка, которая не является расписанием, даёт ошибку', () {
    expect(
      () => ScheduleJsonParser.parse('[]'),
      throwsA(isA<ScheduleParseException>()),
    );
  });
}
