import 'dart:convert';
import 'package:http/http.dart' as http;
import 'constants.dart';

class ApiResponse {
  final int statusCode;
  final Map<String, dynamic>? data;
  final String? error;

  ApiResponse({
    required this.statusCode,
    this.data,
    this.error,
  });

  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  factory ApiResponse.fromHttpResponse(http.Response response) {
    Map<String, dynamic>? body;
    try {
      if (response.body.isNotEmpty) {
        body = jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {
      // body not JSON
    }
    return ApiResponse(
      statusCode: response.statusCode,
      data: body,
      error: body?['error']?.toString(),
    );
  }
}


class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, [this.statusCode = 0]);

  @override
  String toString() => 'ApiException:  (status: )';
}

class ApiClient {
  final String baseUrl;
  String? _token;

  ApiClient({String? baseUrl}) : baseUrl = baseUrl ?? AppConstants.baseUrl;

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  void setToken(String? token) {
    _token = token;
  }

  String? get token => _token;

  Future<ApiResponse> get(String endpoint,
      {Map<String, String>? queryParams}) async {
    final uri = Uri.parse('$baseUrl$endpoint')
        .replace(queryParameters: queryParams);
    try {
      final response = await http.get(uri, headers: _headers);
      return ApiResponse.fromHttpResponse(response);
    } catch (e) {
      return ApiResponse(
        statusCode: 0,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  Future<ApiResponse> post(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http.post(
        uri,
        headers: _headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return ApiResponse.fromHttpResponse(response);
    } catch (e) {
      return ApiResponse(
        statusCode: 0,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  Future<ApiResponse> patch(String endpoint,
      {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http.patch(
        uri,
        headers: _headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return ApiResponse.fromHttpResponse(response);
    } catch (e) {
      return ApiResponse(
        statusCode: 0,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  Future<ApiResponse> delete(String endpoint) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http.delete(uri, headers: _headers);
      return ApiResponse.fromHttpResponse(response);
    } catch (e) {
      return ApiResponse(
        statusCode: 0,
        error: 'Network error: ${e.toString()}',
      );
    }
  }
}

