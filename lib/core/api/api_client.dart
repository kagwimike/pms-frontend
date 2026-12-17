import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../auth/auth_storage.dart';
import 'api_transport.dart';

class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final Map<String, dynamic>? meta;

  ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.meta,
  });

  factory ApiResponse.fromHttpResponse(http.Response response) {
    final dynamic responseData =
        response.body.isEmpty ? null : jsonDecode(response.body);
    if (responseData is Map) {
      return ApiResponse<T>(
        success: response.statusCode < 400 && responseData['success'] != false,
        message: responseData['message']?.toString(),
        data: responseData['data'] as T?,
        meta: responseData['meta'] is Map
            ? Map<String, dynamic>.from(responseData['meta'] as Map)
            : null,
      );
    }
    return ApiResponse<T>(
      success: response.statusCode < 400,
      data: responseData as T?,
    );
  }

  factory ApiResponse.error(String message) {
    return ApiResponse<T>(
      success: false,
      message: message,
    );
  }
}

class ApiClient {
  static final ApiTransport _transport = ApiTransport();

  static String _errorMessage(Object error) {
    if (error is ApiException) return error.message;
    return error.toString();
  }

  static Uri _uri(String path, [Map<String, dynamic>? queryParameters]) {
    return _transport.uri(
      path,
      queryParameters: queryParameters?.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  static Future<ApiResponse<dynamic>> _parse(http.Response response) async {
    try {
      final result = ApiResponse<dynamic>.fromHttpResponse(response);
      if (response.statusCode == 401) {
        await AuthStorage.clearTokens();
      }
      if (!result.success && result.message == null) {
        return ApiResponse.error(
            'Request failed with status ${response.statusCode}');
      }
      return result;
    } on FormatException {
      return ApiResponse.error('The server returned an invalid response');
    }
  }

  static Future<ApiResponse<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool withAuth = true,
  }) async {
    try {
      final response = await _transport.get(
        _uri(path, queryParameters),
        headers: withAuth ? null : {'Authorization': ''},
      );
      return await _parse(response);
    } catch (error) {
      return ApiResponse.error(_errorMessage(error));
    }
  }

  static Future<ApiResponse<dynamic>> post(
    String path,
    dynamic data, {
    bool withAuth = true,
  }) async {
    try {
      final response = await _transport.post(
        _uri(path),
        headers: withAuth ? null : {'Authorization': ''},
        body: jsonEncode(data),
      );
      return await _parse(response);
    } catch (error) {
      return ApiResponse.error(_errorMessage(error));
    }
  }

  static Future<ApiResponse<dynamic>> put(
    String path,
    dynamic data, {
    bool withAuth = true,
  }) async {
    try {
      final response = await _transport.put(
        _uri(path),
        headers: withAuth ? null : {'Authorization': ''},
        body: jsonEncode(data),
      );
      return await _parse(response);
    } catch (error) {
      return ApiResponse.error(_errorMessage(error));
    }
  }

  static Future<ApiResponse<dynamic>> delete(
    String path, {
    bool withAuth = true,
  }) async {
    try {
      final response = await _transport.delete(
        _uri(path),
        headers: withAuth ? null : {'Authorization': ''},
      );
      return await _parse(response);
    } catch (error) {
      return ApiResponse.error(_errorMessage(error));
    }
  }

  static Future<ApiResponse<dynamic>> postMultipart(
    String path, {
    required Map<String, dynamic> fields,
    List<XFile> images = const [],
  }) async {
    try {
      final request = http.MultipartRequest('POST', _uri(path));
      fields.forEach((key, value) {
        if (value != null) request.fields[key] = value.toString();
      });
      for (var index = 0; index < images.length; index++) {
        final image = images[index];
        request.files.add(
          http.MultipartFile.fromBytes(
            'image$index',
            await image.readAsBytes(),
            filename: image.name,
          ),
        );
      }
      final streamed = await _transport.send(request);
      return await _parse(await http.Response.fromStream(streamed));
    } catch (error) {
      return ApiResponse.error(_errorMessage(error));
    }
  }
}
