class WeekDays {
  const WeekDays._();

  static const List<String> short = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  static const List<String> full = [
    'Понедельник',
    'Вторник',
    'Среда',
    'Четверг',
    'Пятница',
    'Суббота',
    'Воскресенье',
  ];

  static String fullName(int dayOfWeek) {
    if (dayOfWeek < 0 || dayOfWeek >= full.length) {
      return 'День $dayOfWeek';
    }
    return full[dayOfWeek];
  }
}
