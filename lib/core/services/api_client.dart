import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.kalcera.cloud',
  );

  /// Mengubah path relatif seperti `/media/abc.jpg` menjadi URL penuh.
  static String resolveMediaUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final cleanPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$cleanBase$cleanPath';
  }

  String? _token;
  void Function()? onUnauthorized;

  void setToken(String? token) => _token = token;
  String? get token => _token;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null && _token!.isNotEmpty)
      'Authorization': 'Bearer $_token',
  };

  Uri _uri(String path, [Map<String, String>? query]) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$normalized').replace(queryParameters: query);
  }

  dynamic _handle(http.Response res) {
    if (res.statusCode == 204 || res.body.isEmpty) return null;

    Map<String, dynamic> decoded = {};
    try {
      decoded = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(res.statusCode, 'Respons server tidak valid');
    }

    if (res.statusCode == 401) {
      onUnauthorized?.call();
      throw ApiException(
        401,
        decoded['error']?.toString() ?? 'Sesi berakhir, silakan login ulang',
      );
    }

    if (res.statusCode >= 400) {
      throw ApiException(
        res.statusCode,
        decoded['error']?.toString() ?? 'Terjadi kesalahan (${res.statusCode})',
      );
    }

    return decoded.containsKey('data') ? decoded['data'] : decoded;
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    final res = await http.get(_uri(path, query), headers: _headers);
    return _handle(res);
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final res = await http.post(
      _uri(path),
      headers: _headers,
      body: body == null ? null : jsonEncode(body),
    );
    return _handle(res);
  }

  Future<dynamic> put(String path, {Object? body}) async {
    final res = await http.put(
      _uri(path),
      headers: _headers,
      body: body == null ? null : jsonEncode(body),
    );
    return _handle(res);
  }

  Future<dynamic> uploadFile(
    String path, {
    required String field,
    required Uint8List bytes,
    required String filename,
    Map<String, String>? fields,
  }) {
    return uploadFiles(
      path,
      field: field,
      files: [(bytes: bytes, filename: filename)],
      fields: fields,
    );
  }

  Future<dynamic> uploadFiles(
    String path, {
    required String field,
    required List<({Uint8List bytes, String filename})> files,
    Map<String, String>? fields,
  }) async {
    final req = http.MultipartRequest('POST', _uri(path));
    if (_token != null && _token!.isNotEmpty) {
      req.headers['Authorization'] = 'Bearer $_token';
    }
    if (fields != null && fields.isNotEmpty) {
      req.fields.addAll(fields);
    }
    for (final file in files) {
      req.files.add(
        http.MultipartFile.fromBytes(
          field,
          file.bytes,
          filename: file.filename,
        ),
      );
    }
    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    return _handle(res);
  }

  Future<dynamic> delete(String path) async {
    final res = await http.delete(_uri(path), headers: _headers);
    return _handle(res);
  }
}