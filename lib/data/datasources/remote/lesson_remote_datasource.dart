import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:schedule_generator/domain/entity/app_settings.dart';

class LessonRemoteDataSource {
  final Dio _dio;

  LessonRemoteDataSource({String baseUrl = AppSettings.defaultServerUrl})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl.replaceFirst(RegExp(r'/+$'), ''),
          connectTimeout: const Duration(seconds: 10),
        ),
      );

  Future<String> fetchScheduleJson(String query) async {
    final response = await _dio.get(
      '/schedule',
      queryParameters: {'query': query},
    );

    final data = response.data;

    if (data is String) {
      return data;
    }

    return jsonEncode(data);
  }
}
