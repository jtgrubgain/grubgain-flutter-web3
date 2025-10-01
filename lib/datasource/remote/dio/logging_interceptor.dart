import 'package:app/helper/app_logger.dart';
import 'package:dio/dio.dart';

class LoggingInterceptor extends InterceptorsWrapper {
  int maxCharactersPerLine = 500;

  static const String pinkColor = '\x1B[35m'; // Request
  static const String greenColor = '\x1B[32m'; // Response
  static const String redColor = '\x1B[31m'; // Error

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    AppLogger.debug('$pinkColor*** Request ***');
    AppLogger.debug('$pinkColor: ${options.uri}');
    AppLogger.debug('$pinkColor: ${options.method}');
    AppLogger.debug('$pinkColor: ${options.headers}');

    if (options.data != null) {
      AppLogger.debug('$pinkColor Body: ${options.data}');
    }
    if (options.queryParameters.isNotEmpty) {
      AppLogger.debug('$pinkColor Parameters: ${options.queryParameters}');
    }

    AppLogger.debug('$pinkColor*** End of Request ***');
    return super.onRequest(options, handler);
  }

  @override
  Future<void> onResponse(Response response, ResponseInterceptorHandler handler) async {
    AppLogger.info('$greenColor*** Response ***');
    AppLogger.info('$greenColor: ${response.requestOptions.uri}');
    AppLogger.info('$greenColor Code: ${response.statusCode}');
    AppLogger.info('$greenColor: ${response.headers}');

    final responseString = response.data.toString();
    if (responseString.length > maxCharactersPerLine) {
      AppLogger.info('$greenColor Body (truncated):');
      final iterations = (responseString.length / maxCharactersPerLine).ceil();
      for (int i = 0; i < iterations; i++) {
        final start = i * maxCharactersPerLine;
        final end = (start + maxCharactersPerLine > responseString.length) ? responseString.length : start + maxCharactersPerLine;
        AppLogger.info('$greenColor${responseString.substring(start, end)}');
      }
    } else {
      AppLogger.info('$greenColor Body: $responseString');
    }

    AppLogger.info('$greenColor*** End of Response ***');
    return super.onResponse(response, handler);
  }

  @override
  Future<void> onError(DioError err, ErrorInterceptorHandler handler) async {
    AppLogger.error('$redColor*** Error ***');
    AppLogger.error('$redColor: ${err.requestOptions.uri}');
    AppLogger.error('$redColor Code: ${err.response?.statusCode}');
    AppLogger.error('$redColor Message: ${err.message}');

    if (err.response != null) {
      final errorResponse = err.response!.data.toString();
      if (errorResponse.length > maxCharactersPerLine) {
        AppLogger.error('$redColor Response Body (truncated):');
        final iterations = (errorResponse.length / maxCharactersPerLine).ceil();
        for (int i = 0; i < iterations; i++) {
          final start = i * maxCharactersPerLine;
          final end = (start + maxCharactersPerLine > errorResponse.length) ? errorResponse.length : start + maxCharactersPerLine;
          AppLogger.error(errorResponse.substring(start, end));
        }
      } else {
        AppLogger.error('$redColor Response Body: $errorResponse');
      }
    }

    AppLogger.error('$redColor*** End of Error ***');
    return super.onError(err, handler);
  }
}
