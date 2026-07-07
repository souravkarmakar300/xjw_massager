import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

class ApiClient {
  final Dio _dio;

  ApiClient()
      : _dio = Dio(
          BaseOptions(
            baseUrl: AppConstants.baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            headers: {
              'Accept': 'application/json',
            },
          ),
        ) {
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  Future<Map<String, dynamic>> post(String apicall, Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(
        apicall,
        data: FormData.fromMap(data),
      );
      
      if (response.data is Map<String, dynamic>) {
        return response.data;
      } else if (response.data is List<dynamic>) {
        return {'error': false, 'data': response.data};
      } else if (response.data is String) {
        String dataString = response.data.toString().trim();
        // PHP API accidentally appends [] at the end of some JSON responses due to double echo
        if (dataString.endsWith('}[]') || dataString.endsWith('][]')) {
          dataString = dataString.substring(0, dataString.length - 2);
        }
        
        try {
          final decoded = json.decode(dataString);
          if (decoded is Map<String, dynamic>) {
            return decoded;
          } else if (decoded is List<dynamic>) {
            return {'error': false, 'data': decoded};
          }
        } catch (e) {
          // Sometimes PHP API might return string if error is not properly JSON encoded
          // e.g. "Booking Cancelled Successfully."
          bool isSuccess = dataString.toLowerCase().contains('success');
          return {'error': !isSuccess, 'message': dataString};
        }
      }
      return {'error': true, 'message': 'Unknown response format: ${response.data}'};
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return {'error': true, 'message': 'An unexpected error occurred: $e'};
    }
  }

  Future<dynamic> get(String apicall, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await _dio.get(
        apicall,
        queryParameters: queryParameters,
      );
      
      if (response.data is Map<String, dynamic>) {
        return response.data;
      } else if (response.data is List<dynamic>) {
        return {'error': false, 'data': response.data};
      } else if (response.data is String) {
        String dataString = response.data.toString().trim();
        // PHP API accidentally appends [] at the end of some JSON responses
        if (dataString.endsWith('}[]') || dataString.endsWith('][]')) {
          dataString = dataString.substring(0, dataString.length - 2);
        }
        
        try {
          final decoded = json.decode(dataString);
          if (decoded is Map<String, dynamic>) {
            return decoded;
          } else if (decoded is List<dynamic>) {
            return {'error': false, 'data': decoded};
          }
        } catch (e) {
          return {'error': true, 'message': response.data};
        }
      }
      return {'error': true, 'message': 'Unknown response format: ${response.data}'};
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return {'error': true, 'message': 'An unexpected error occurred: $e'};
    }
  }

  Map<String, dynamic> _handleDioError(DioException error) {
    String message;
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'Connection timed out. Please check your internet connection.';
        break;
      case DioExceptionType.badResponse:
        message = 'Server error: ${error.response?.statusCode}';
        break;
      case DioExceptionType.connectionError:
        message = 'No internet connection.';
        break;
      default:
        message = 'Network error occurred.';
        break;
    }
    return {'error': true, 'message': message};
  }
}
