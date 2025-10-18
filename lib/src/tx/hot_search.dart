import '../http.dart';
import 'dart:convert';

Future<List<String>> txHotSearch() async {
  // 与 JS 对齐：使用 musicu 热词接口
  final uri = Uri.parse('https://u.y.qq.com/cgi-bin/musicu.fcg');
  final body = {
    'comm': {
      'ct': '19',
      'cv': '1803',
      'guid': '0',
      'patch': '118',
      'psrf_access_token_expiresAt': 0,
      'psrf_qqaccess_token': '',
      'psrf_qqopenid': '',
      'psrf_qqunionid': '',
      'tmeAppID': 'qqmusic',
      'tmeLoginType': 0,
      'uin': '0',
      'wid': '0',
    },
    'hotkey': {
      'method': 'GetHotkeyForQQMusicPC',
      'module': 'tencent_musicsoso_hotkey.HotkeyService',
      'param': {'search_id': '', 'uin': 0},
    },
  };
  final resp = await HttpHelper.fetch(
    uri,
    method: 'POST',
    headers: const {
      'Content-Type': 'application/json',
      'Referer': 'https://y.qq.com/portal/player.html',
    },
    body: jsonEncode(body),
  );
  final data = resp.body as Map<String, dynamic>;
  if ((data['code'] ?? -1) != 0 ||
      (data['hotkey'] is! Map) ||
      (((data['hotkey'] as Map)['code'] ?? -1) != 0)) {
    throw Exception('tx hot search failed');
  }
  final vec =
      (((data['hotkey'] as Map)['data'] as Map?)?['vec_hotkey'] as List? ??
      <dynamic>[]);
  return vec
      .map((e) => (e as Map)['query'] as String? ?? '')
      .where((s) => s.isNotEmpty)
      .cast<String>()
      .toList();
}
