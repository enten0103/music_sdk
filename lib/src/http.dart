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
      // 先用 UTF-8（允许畸形）解码并尝试 JSON 解析；失败则回退到 latin1 再解析
      final textUtf8 = const Utf8Decoder(allowMalformed: true).convert(bytes);
      try {
        data = json.decode(textUtf8);
      } catch (_) {
        try {
          final textLatin1 = latin1.decode(bytes);
          data = json.decode(textLatin1);
        } catch (_) {
          // 最后退回文本（UTF-8 畸形容错）
          data = textUtf8;
        }
      }
    } else if (format == 'text') {
      // 文本同样允许畸形 UTF-8，以避免 FormatException
      data = const Utf8Decoder(allowMalformed: true).convert(bytes);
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
