import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:dio_http2_adapter/dio_http2_adapter.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class CalculationDioFactory {
  CalculationDioFactory._();

  static const String upBaseUrl = 'https://calc.erp-apex.com/';

  // Local development API.
  static const String localBaseUrl = 'http://192.168.1.253:5050';

  static Dio create({String? baseUrl}) {
    final resolvedBaseUrl = baseUrl ?? upBaseUrl;
    final uri = Uri.parse(resolvedBaseUrl);

    final dio = Dio(
      BaseOptions(
        baseUrl: upBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // Use HTTP/2 only for HTTPS Calculation API.
    if (uri.scheme == 'https') {
      dio.httpClientAdapter = Http2Adapter(
        ConnectionManager(
          idleTimeout: const Duration(seconds: 15),
          handshakeTimeout: const Duration(seconds: 15),
          supportedProtocols: const ['h2', 'http/1.1'],
        ),
        fallbackAdapter: IOHttpClientAdapter(),
      );
    }

    // Keep verbose logging in debug mode only.
    if (kDebugMode) {
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
        ),
      );
    }

    return dio;
  }
}
