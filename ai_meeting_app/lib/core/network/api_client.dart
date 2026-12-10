import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum ApiErrorType { network, aiApi, server, unauthorized, validation, unknown }

class ApiException implements Exception {
  final String message;
  final ApiErrorType type;
  final int? statusCode;
  final String? code;

  const ApiException({
    required this.message,
    required this.type,
    this.statusCode,
    this.code,
  });

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._internal() {
    const envBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    final baseUrl = envBaseUrl.isNotEmpty
        ? envBaseUrl
        : (!kIsWeb && defaultTargetPlatform == TargetPlatform.android
            ? 'http://10.0.2.2:3080'
            : 'http://localhost:3080');

    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 60),
        headers: const {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            final token = await user.getIdToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio dio;

  static ApiException mapDioError(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return const ApiException(
          message: 'No internet connection or server unreachable.',
          type: ApiErrorType.network,
        );
      }

      final status = error.response?.statusCode;
      final data = error.response?.data;
      final serverMessage = data is Map<String, dynamic>
          ? (data['message'] as String?)
          : null;
      final code = data is Map<String, dynamic>
          ? (data['code'] as String?)
          : null;

      if (status == 401) {
        return ApiException(
          message: serverMessage ?? 'Session expired. Please sign in again.',
          type: ApiErrorType.unauthorized,
          statusCode: status,
          code: code,
        );
      }
      if (status == 502 || status == 503 || (code != null && code.startsWith('AI_'))) {
        return ApiException(
          message: serverMessage ?? 'The AI service returned an error. Your notes are saved.',
          type: ApiErrorType.aiApi,
          statusCode: status,
          code: code,
        );
      }
      if (status != null && status >= 500) {
        return ApiException(
          message: serverMessage ?? 'Something went wrong on our end (500).',
          type: ApiErrorType.server,
          statusCode: status,
          code: code,
        );
      }
      if (status == 400 || status == 422) {
        return ApiException(
          message: serverMessage ?? 'Please check your input and try again.',
          type: ApiErrorType.validation,
          statusCode: status,
          code: code,
        );
      }

      return ApiException(
        message: serverMessage ?? error.message ?? 'Unexpected network error.',
        type: ApiErrorType.unknown,
        statusCode: status,
        code: code,
      );
    }

    return ApiException(
      message: error.toString(),
      type: ApiErrorType.unknown,
    );
  }
}
