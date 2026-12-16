import 'package:dio/dio.dart';

class LessonRemoteDataSource {
  final Dio _dio;

  LessonRemoteDataSource()
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'http://192.168.1.5:5000/api',
          connectTimeout: const Duration(seconds: 10),
        ),
      );

  Future<String> fetchScheduleJson(String query) async {
    final response = await _dio.get(
      '/schedule',
      queryParameters: {'query': query},
    );
    // Возвращаем сырую строку JSON, чтобы её распарсил наш парсер
    return response.data.toString();
  }
}
