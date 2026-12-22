import 'package:dio/dio.dart';

class ScheduleApiException implements Exception {
  final String message;

  const ScheduleApiException(this.message);

  @override
  String toString() => message;

  factory ScheduleApiException.fromDio(
    DioException error, {
    required String query,
  }) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ScheduleApiException(
          'Сервер не ответил за отведённое время. '
          'Проверьте подключение и попробуйте ещё раз.',
        );

      case DioExceptionType.connectionError:
        return const ScheduleApiException(
          'Не удалось подключиться к серверу. '
          'Проверьте адрес сервера, подключение к сети '
          'и убедитесь, что сервер запущен.',
        );

      case DioExceptionType.badCertificate:
        return const ScheduleApiException(
          'Не удалось установить защищённое соединение с сервером. '
          'Проверьте сертификат сервера.',
        );

      case DioExceptionType.cancel:
        return const ScheduleApiException('Запрос был отменён.');

      case DioExceptionType.badResponse:
        return _fromStatusCode(
          error.response?.statusCode,
          error.response?.data,
          query,
        );

      case DioExceptionType.transformTimeout:
      case DioExceptionType.unknown:
        return const ScheduleApiException(
          'Произошла ошибка при обращении к серверу. '
          'Проверьте подключение и попробуйте ещё раз.',
        );
    }
  }

  static ScheduleApiException _fromStatusCode(
    int? statusCode,
    dynamic responseData,
    String query,
  ) {
    switch (statusCode) {
      case 400:
        return const ScheduleApiException(
          'Сервер отклонил запрос. Проверьте введённые данные.',
        );

      case 401:
        return const ScheduleApiException(
          'Для доступа к серверу требуется авторизация.',
        );

      case 403:
        return const ScheduleApiException(
          'Сервер запретил доступ к запрашиваемым данным.',
        );

      case 404:
        // Наш Python-сервер возвращает JSON с полем error,
        // когда расписание по запросу не найдено.
        if (responseData is Map && responseData.containsKey('error')) {
          return ScheduleApiException(
            'Расписание по запросу «$query» не найдено. '
            'Проверьте название группы или фамилию преподавателя.',
          );
        }

        return const ScheduleApiException(
          'Запрашиваемый ресурс не найден. '
          'Проверьте адрес сервера.',
        );

      case 408:
        return const ScheduleApiException(
          'Время ожидания ответа сервера истекло. '
          'Попробуйте ещё раз.',
        );

      case 429:
        return const ScheduleApiException(
          'Слишком много запросов. Попробуйте немного позже.',
        );

      case 500:
        return const ScheduleApiException(
          'На сервере произошла внутренняя ошибка. '
          'Попробуйте позже.',
        );

      case 502:
      case 503:
      case 504:
        return const ScheduleApiException(
          'Сервер временно недоступен. Попробуйте позже.',
        );

      default:
        return ScheduleApiException(
          statusCode == null
              ? 'Не удалось получить ответ от сервера.'
              : 'Сервер вернул ошибку (HTTP $statusCode).',
        );
    }
  }
}
