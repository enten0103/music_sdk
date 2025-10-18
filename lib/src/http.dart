import 'dart:convert';
import 'package:http/http.dart' as http;

class HttpResponse<T> {
  final int statusCode;
  final Map<String, String> headers;
  final T? body;
  final List<int>? raw;
  HttpResponse({
    required this.statusCode,
    required this.headers,
    this.body,
    this.raw,
  });
}

class HttpHelper {
  static const _defaultUA =
      'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/60.0.3112.90 Safari/537.36';

  static Future<HttpResponse<dynamic>> fetch(
    Uri uri, {
    String method = 'GET',
    Map<String, String>? headers,
    Object? body,
    Duration timeout = const Duration(seconds: 15),
    String format = 'json',
  }) async {
    final hdrs = {'User-Agent': _defaultUA, ...?headers};
    http.Response resp;
    try {
      switch (method.toUpperCase()) {
        case 'POST':
          resp = await http
              .post(uri, headers: hdrs, body: body)
              .timeout(timeout);
          break;
        case 'PUT':
          resp = await http
              .put(uri, headers: hdrs, body: body)
              .timeout(timeout);
          break;
        case 'PATCH':
          resp = await http
              .patch(uri, headers: hdrs, body: body)
              .timeout(timeout);
          break;
        case 'DELETE':
          resp = await http.delete(uri, headers: hdrs).timeout(timeout);
          break;
        default:
          resp = await http.get(uri, headers: hdrs).timeout(timeout);
      }
    } catch (e) {
      rethrow;
    }

    final bytes = resp.bodyBytes;
    dynamic data;
    if (format == 'json') {
      try {
        data = json.decode(utf8.decode(bytes));
      } catch (_) {
        data = utf8.decode(bytes);
      }
    } else if (format == 'text') {
      data = utf8.decode(bytes);
    } else {
      data = bytes;
    }

    return HttpResponse(
      statusCode: resp.statusCode,
      headers: resp.headers,
      body: data,
      raw: bytes,
    );
  }
}
