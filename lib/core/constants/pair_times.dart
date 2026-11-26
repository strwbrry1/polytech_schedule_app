/// Сетка звонков УлГТУ.
///
/// В JSON расписания времени нет: есть только позиция занятия в массиве дня.
/// Позиция 0 — первая пара. Номер пары в приложении считается с 1 и совпадает
/// с полем [PairSlot.number].
class PairSlot {
  final int number;
  final String start;
  final String end;

  const PairSlot({
    required this.number,
    required this.start,
    required this.end,
  });

  String get range => '$start–$end';
}

class PairTimes {
  const PairTimes._();

  static const List<PairSlot> slots = [
    PairSlot(number: 1, start: '8:30', end: '9:50'),
    PairSlot(number: 2, start: '10:00', end: '11:20'),
    PairSlot(number: 3, start: '11:30', end: '12:50'),
    PairSlot(number: 4, start: '13:30', end: '14:50'),
    PairSlot(number: 5, start: '15:00', end: '16:20'),
    PairSlot(number: 6, start: '16:30', end: '17:50'),
    PairSlot(number: 7, start: '18:00', end: '19:20'),
    PairSlot(number: 8, start: '19:30', end: '20:50'),
  ];

  static PairSlot? byNumber(int pairNumber) {
    for (final slot in slots) {
      if (slot.number == pairNumber) return slot;
    }
    return null;
  }
}
