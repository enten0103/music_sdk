import 'dart:convert';
import '../http.dart';
import 'models.dart';

Future<KgLyricInfo> kgGetLyricByHash(String fileHash) async {
  // 1) 通过歌词搜索接口获取歌词信息（含 ID）
  final searchUri = Uri.parse('https://lyrics.kugou.com/search').replace(
    queryParameters: {
      'ver': '1',
      'man': 'yes',
      'client': 'pc',
      'keyword': fileHash,
      'duration': '0',
      'hash': fileHash,
      'format': 'json',
    },
  );
  final sResp = await HttpHelper.fetch(
    searchUri,
    headers: {'Referer': 'https://www.kugou.com/'},
  );
  if (sResp.statusCode != 200) return const KgLyricInfo(lyric: '');
  final sBody = (sResp.body as Map?)?.cast<String, dynamic>() ?? {};
  final candidates =
      (sBody['candidates'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  if (candidates.isEmpty) return const KgLyricInfo(lyric: '');
  final cand = candidates.first;
  final id = (cand['id'] as num?)?.toInt();
  final accesskey = (cand['accesskey'] as String?) ?? '';
  if (id == null || accesskey.isEmpty) return const KgLyricInfo(lyric: '');

  // 2) 下载歌词内容
  final downUri = Uri.parse('https://lyrics.kugou.com/download').replace(
    queryParameters: {
      'ver': '1',
      'client': 'pc',
      'id': '$id',
      'accesskey': accesskey,
      'fmt': 'lrc', // 优先拿 LRC 文本；若为 krc 可切 fmt=krc 后自行解码
      'charset': 'utf8',
    },
  );
  final dResp = await HttpHelper.fetch(
    downUri,
    headers: {'Referer': 'https://www.kugou.com/'},
  );
  if (dResp.statusCode != 200) return const KgLyricInfo(lyric: '');
  final dBody = (dResp.body as Map?)?.cast<String, dynamic>() ?? {};
  final base64Lyric = (dBody['content'] as String?) ?? '';
  if (base64Lyric.isEmpty) return const KgLyricInfo(lyric: '');
  try {
    final bytes = base64.decode(base64Lyric);
    final text = const Utf8Decoder(allowMalformed: true).convert(bytes);
    return KgLyricInfo(lyric: text);
  } catch (_) {
    return KgLyricInfo(lyric: base64Lyric);
  }
}
