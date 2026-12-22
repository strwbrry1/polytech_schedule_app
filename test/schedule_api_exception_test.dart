import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_generator/data/exceptions/schedule_api_exception.dart';

void main() {
  final requestOptions = RequestOptions(path: '/schedule');

  test('таймаут возвращает понятное сообщение', () {
    final dioError = DioException(
      requestOptions: requestOptions,
      type: DioExceptionType.receiveTimeout,
    );

    final error = ScheduleApiException.fromDio(dioError, query: 'ПИбд-43');

    expect(error.message, contains('Сервер не ответил'));
  });

  test('ошибка подключения возвращает понятное сообщение', () {
    final dioError = DioException(
      requestOptions: requestOptions,
      type: DioExceptionType.connectionError,
    );

    final error = ScheduleApiException.fromDio(dioError, query: 'ПИбд-43');

    expect(error.message, contains('Не удалось подключиться'));
  });

  test('404 от сервера означает отсутствие расписания', () {
    final dioError = DioException(
      requestOptions: requestOptions,
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: requestOptions,
        statusCode: 404,
        data: {'error': 'Расписание для тестовой группы не найдено'},
      ),
    );

    final error = ScheduleApiException.fromDio(
      dioError,
      query: 'Тестовая группа',
    );

    expect(error.message, contains('не найдено'));
    expect(error.message, contains('Тестовая группа'));
  });

  test('500 возвращает сообщение об ошибке сервера', () {
    final dioError = DioException(
      requestOptions: requestOptions,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: requestOptions, statusCode: 500),
    );

    final error = ScheduleApiException.fromDio(dioError, query: 'ПИбд-43');

    expect(error.message, contains('внутренняя ошибка'));
  });
}
