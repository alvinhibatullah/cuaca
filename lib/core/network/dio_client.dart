import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../constants/api_constants.dart';

class DioClient {
  final Dio dio;

  DioClient({Dio? dioOverride})
      : dio = dioOverride ??
            Dio(
              BaseOptions(
                baseUrl: dotenv.env['OWM_BASE_URL'] ?? ApiConstants.baseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final apiKey = dotenv.env['OWM_API_KEY'] ?? ApiConstants.defaultApiKey;
          options.queryParameters['appid'] = apiKey;
          options.queryParameters['lang'] = 'id';
          if (!options.queryParameters.containsKey('units')) {
            options.queryParameters['units'] = 'metric';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          // Automatic retry on transient network errors (max 2 retries)
          final retryCount = error.requestOptions.extra['retryCount'] ?? 0;
          if (retryCount < 2 &&
              (error.type == DioExceptionType.connectionTimeout ||
                  error.type == DioExceptionType.sendTimeout ||
                  error.type == DioExceptionType.receiveTimeout)) {
            error.requestOptions.extra['retryCount'] = retryCount + 1;
            await Future.delayed(Duration(seconds: retryCount + 1));
            try {
              final response = await dio.fetch(error.requestOptions);
              return handler.resolve(response);
            } catch (e) {
              return handler.next(error);
            }
          }
          return handler.next(error);
        },
      ),
    );
  }
}
