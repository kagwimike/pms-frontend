import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config.dart';
import '../auth/auth_storage.dart';

class ApiException implements Exception {
  final String message;
  final String? code;
  final bool requiresUpgrade;
  final int? statusCode;

  const ApiException(
    this.message, {
    this.code,
    this.requiresUpgrade = false,
    this.statusCode,
  });

  @override
  String toString() => message;
}

class ApiTransport extends http.BaseClient {
  static final ApiTransport _instance = ApiTransport._();

  factory ApiTransport() => _instance;

  ApiTransport._();

  final http.Client _inner = http.Client();

  Uri uri(String path, {Map<String, String>? queryParameters}) {
    final parsedPath = Uri.tryParse(path);
    if (parsedPath != null && parsedPath.hasScheme) {
      return parsedPath.replace(queryParameters: queryParameters);
    }
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('${AppConfig.apiBaseUrl}$normalizedPath')
        .replace(queryParameters: queryParameters);
  }

  Map<String, dynamic> decodeResponse(
    http.Response response, {
    String defaultError = 'An error occurred',
  }) {
    dynamic decoded;
    try {
      decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
    } on FormatException {
      throw const ApiException('Failed to parse server response');
    }

    if (decoded is! Map) {
      throw const ApiException('Unexpected server response');
    }
    final body = Map<String, dynamic>.from(decoded);
    if (response.statusCode >= 400) {
      final code = body['code']?.toString();
      throw ApiException(
        body['message']?.toString() ??
            '$defaultError (Status ${response.statusCode})',
        code: code,
        requiresUpgrade: body['requires_upgrade'] == true ||
            code == 'UNIT_QUOTA_EXCEEDED' ||
            code == 'SUBSCRIPTION_EXPIRED',
        statusCode: response.statusCode,
      );
    }
    return body;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    request.headers.putIfAbsent('Accept', () => 'application/json');
    if (request is! http.MultipartRequest) {
      request.headers.putIfAbsent('Content-Type', () => 'application/json');
    }

    final skipAuth = request.headers['Authorization'] == '';
    final token = skipAuth ? null : await AuthStorage.getAccessToken();
    if (skipAuth || token == null || token.isEmpty) {
      request.headers.remove('Authorization');
    } else {
      request.headers['Authorization'] = 'Bearer $token';
    }

    final response = await _inner.send(request);
    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
    }
    return response;
  }

  @override
  void close() {
    _inner.close();
  }
}
