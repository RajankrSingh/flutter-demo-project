import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/job.dart';

/// Fetches jobs through Dio with a mock interceptor (local JSON asset).
class JobApiService {
  JobApiService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://mock.api.tradeshift',
                connectTimeout: const Duration(seconds: 8),
              ),
            ) {
    _dio.interceptors.add(_MockJobsInterceptor());
  }

  final Dio _dio;

  Future<List<Job>> fetchAllJobs() async {
    final response = await _dio.get<List<dynamic>>('/jobs');
    final data = response.data;
    if (data == null) return [];
    return data
        .map((e) => Job.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}

class _MockJobsInterceptor extends Interceptor {
  static const _assetPath = 'assets/data/jobs.json';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Defer async work via microtask chain compatible with Dio.
    Future<void>(() async {
      try {
        await Future<void>.delayed(const Duration(milliseconds: 650));
        final raw = await rootBundle.loadString(_assetPath);
        final decoded = jsonDecode(raw) as List<dynamic>;
        handler.resolve(
          Response<List<dynamic>>(
            requestOptions: options,
            statusCode: 200,
            data: decoded,
          ),
        );
      } catch (e, st) {
        handler.reject(
          DioException(
            requestOptions: options,
            error: e,
            stackTrace: st,
            type: DioExceptionType.unknown,
          ),
        );
      }
    });
  }
}
