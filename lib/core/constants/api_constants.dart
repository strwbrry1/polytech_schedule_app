class ApiConstants {
  ApiConstants._();

  /// Базовый URL сайта Политеха (замените на реальный)
  static const String baseUrl = 'https://time.ulstu.ru';

  /// Эндпоинт для получения расписания
  static const String scheduleEndpoint = '/timetable';

  /// Эндпоинт авторизации
  static const String loginEndpoint = '/login';

  /// Заголовки по умолчанию
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
  };

  /// Таймаут запросов в секундах
  static const int requestTimeoutSeconds = 30;
}
