import '../http.dart';
import 'models.dart';
import 'dart:convert';

/// 使用 musicu 接口的搜索实现，尽量与 JS 侧保持一致。
/// 模块默认 "music.search.SearchCgiService" 方法 "DoSearchForQQMusic"。
Future<TxSearchResult> txSearchSongsMusicu(
  String keyword, {
  int page = 1,
  int limit = 30,
}) async {
  // 与 JS 侧保持一致，使用顶层 comm + req，并调用 DoSearchForQQMusicLite
  final uri = Uri.parse('https://u.y.qq.com/cgi-bin/musicu.fcg');
  final body = {
    'comm': {
      'ct': 11,
      'cv': '1003006',
      'v': '1003006',
      'os_ver': '12',
      'phonetype': '0',
      'devicelevel': '31',
      'tmeAppID': 'qqmusiclight',
      'nettype': 'NETWORK_WIFI',
    },
    'req': {
      'module': 'music.search.SearchCgiService',
      'method': 'DoSearchForQQMusicLite',
      'param': {
        'query': keyword,
        'search_type': 0,
        'num_per_page': limit,
        'page_num': page,
        'nqc_flag': 0,
        'grp': 1,
      },
    },
  };
  final resp = await HttpHelper.fetch(
    uri,
    method: 'POST',
    headers: const {
      'Content-Type': 'application/json',
      'Referer': 'https://y.qq.com/',
      'Origin': 'https://y.qq.com',
      // 与 JS UA 对齐，减少风控
      'User-Agent':
          'Mozilla/5.0 (compatible; MSIE 9.0; Windows NT 6.1; WOW64; Trident/5.0)',
    },
    body: jsonEncode(body),
  );
  final data = resp.body as Map<String, dynamic>;

  // 按 JS 逻辑判断 code
  final int code = (data['code'] ?? -1) as int;
  final Map<String, dynamic> req =
      (data['req'] as Map<String, dynamic>? ?? <String, dynamic>{});
  final int reqCode = (req['code'] ?? -1) as int;

  if (code != 0 || reqCode != 0) {
    throw Exception('tx musicu search failed: code=$code, reqCode=$reqCode');
  }

  final Map<String, dynamic> reqData =
      (req['data'] as Map<String, dynamic>? ?? <String, dynamic>{});
  final Map<String, dynamic> bodyMap =
      (reqData['body'] as Map<String, dynamic>? ?? reqData);
  final List list = (bodyMap['item_song'] as List? ?? <dynamic>[]);

  // total 从 meta.estimate_sum 读取
  final int total =
      (reqData['meta'] is Map &&
          (reqData['meta'] as Map)['estimate_sum'] is int)
      ? (reqData['meta'] as Map)['estimate_sum'] as int
      : 0;

  final items = <TxSongBrief>[];
  for (final it in list) {
    final m = (it as Map).cast<String, dynamic>();
    final singers = (m['singer'] as List? ?? [])
        .map((e) => (e as Map<String, dynamic>)['name'] as String)
        .toList();
    final album = (m['album'] as Map<String, dynamic>? ?? {});

    // 名称拼接 title_extra，保持与 JS 一致
    final baseName = (m['name'] ?? m['songname'] ?? '') as String;
    final titleExtra = (m['title_extra'] ?? '') as String;
    final fullName = titleExtra.isNotEmpty ? (baseName + titleExtra) : baseName;

    items.add(
      TxSongBrief(
        id: (m['id'] ?? 0) as int,
        mid: (m['mid'] ?? m['songmid'] ?? '') as String,
        name: fullName,
        artists: singers,
        duration: (m['interval'] ?? 0) as int,
        album: (album['name'] ?? m['albumname'] ?? '') as String,
        albumMid: (album['mid'] ?? m['albummid'] ?? '') as String,
        raw: m,
      ),
    );
  }

  return TxSearchResult(items: items, total: total, page: page, limit: limit);
}
