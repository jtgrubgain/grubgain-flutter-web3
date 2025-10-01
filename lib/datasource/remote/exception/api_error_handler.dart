import 'package:dio/dio.dart';

class ApiErrorHandler {
  static dynamic getMessage(error) {
    dynamic errorDescription = "";
    if (error is Exception) {
      try {
        if (error is DioError) {
          switch (error.type) {
            case DioErrorType.cancel:
              errorDescription = "Request to API server was cancelled";
              break;
            case DioErrorType.connectionTimeout:
              errorDescription = "Connection timeout with API server";
              break;
            case DioErrorType.unknown:
              errorDescription = "Connection to API server failed due to internet connection";
              break;
            case DioErrorType.receiveTimeout:
              errorDescription = "Receive timeout in connection with API server";
              break;
            case DioErrorType.badResponse:
              final statusCode = error.response?.statusCode;
              if (statusCode != null) {
                switch (statusCode) {
                  case 400:
                    errorDescription = "Bad request (400)";
                    break;
                  case 401:
                    errorDescription = "Unauthorized (401)";
                    break;
                  case 403:
                    errorDescription = "Forbidden (403)";
                    break;
                  case 404:
                    errorDescription = "Not found (404)";
                    break;
                  case 500:
                    errorDescription = "Internal server error (500)";
                    break;
                  case 503:
                    errorDescription = "Service unavailable (503)";
                    break;
                  default:
                    errorDescription = "Failed to load data - status code: $statusCode";
                }
              } else {
                errorDescription = "Failed to load data - unknown status code";
              }
              break;
            case DioErrorType.sendTimeout:
              errorDescription = "Send timeout with server";
              break;
            case DioErrorType.badCertificate:
              break;
            case DioErrorType.connectionError:
              break;
          }
        } else {
          errorDescription = "Unexpected error occurred";
        }
      } on FormatException catch (e) {
        errorDescription = e.toString();
      }
    } else {
      errorDescription = "is not a subtype of exception";
    }
    return errorDescription;
  }
}
