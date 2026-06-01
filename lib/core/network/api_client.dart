import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../config/env_config.dart';
import '../constants/app_constants.dart';
import 'interceptors/logging_interceptor.dart';

part 'api_client.g.dart';

class ApiClient {
  final Dio dio;

  ApiClient({required this.dio}) {
    dio.options.baseUrl = EnvConfig.instance.baseUrl;
    dio.options.connectTimeout = const Duration(
      milliseconds: AppConstants.apiTimeout,
    );
    dio.options.receiveTimeout = const Duration(
      milliseconds: AppConstants.apiTimeout,
    );
    dio.options.headers = {
      'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko)',
      'Accept': 'application/json',
    };

    dio.interceptors.add(CustomLoggingInterceptor());
    // Note: Auth interceptor can be added here
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data}) async {
    return dio.post(path, data: data);
  }

  // You can extend with put, delete, and retry logic.
}

@riverpod
ApiClient apiClient(ApiClientRef ref) {
  return ApiClient(dio: Dio());
}
