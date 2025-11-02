// Create this file: Core/services/api_service.dart
import 'package:dio/dio.dart';

class ApiService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://yemensooq.dev-options.com/api',
    connectTimeout: Duration(seconds: 30),
    receiveTimeout: Duration(seconds: 30),
  ));

  // Register user
  static Future<Map<String, dynamic>> registerUser(Map<String, dynamic> userData) async {
    try {
      print("🔄 Sending registration data to API...");
      print("📝 Data: $userData");

      final response = await _dio.post(
        '/auth/register',
        data: userData,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      print("📡 Registration API Response: ${response.statusCode} - ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': 'Registration successful!',
          'data': response.data,
          'token': response.data['token'] ?? response.data['access_token'],
          'user': response.data['user'] ?? response.data['data'],
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Registration failed',
          'errors': response.data['errors'],
        };
      }
    } on DioException catch (e) {
      print("💥 Dio Error: ${e.message}");
      print("💥 Response: ${e.response?.data}");

      String errorMessage = 'Network error occurred';
      Map<String, dynamic>? errors;

      if (e.response != null) {
        errorMessage = e.response?.data['message'] ??
            e.response?.data['error'] ??
            'Server error (${e.response?.statusCode})';
        errors = e.response?.data['errors'];
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Connection timeout';
      } else if (e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Server response timeout';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'No internet connection';
      }

      return {
        'success': false,
        'message': errorMessage,
        'errors': errors,
      };
    } catch (e) {
      print("💥 Unexpected error: $e");
      return {
        'success': false,
        'message': 'Unexpected error: $e',
      };
    }
  }
}