import '../http.dart';

Future<List<String>> txTipSearch(String keyword) async {
  final uri = Uri.parse('https://c.y.qq.com/splcloud/fcgi-bin/smartbox_new.fcg')
      .replace(
        queryParameters: {
          'is_xml': '0',
          'format': 'json',
          'key': keyword,
          'loginUin': '0',
          'hostUin': '0',
          'inCharset': 'utf8',
          'outCharset': 'utf-8',
          'notice': '0',
          'platform': 'yqq',
          'needNewCode': '0',
        },
      );
  final resp = await HttpHelper.fetch(
    uri,
    headers: const {'Referer': 'https://y.qq.com/portal/player.html'},
  );
  final data = resp.body as Map<String, dynamic>;
  if ((data['code'] ?? -1) != 0) throw Exception('tx tip search failed');
  final raw = (data['data'] as Map<String, dynamic>? ?? {});
  final songs = (raw['song']?['itemlist'] as List? ?? <dynamic>[]);
  return songs
      .map((e) => (e as Map<String, dynamic>)['name'] as String? ?? '')
      .where((s) => s.isNotEmpty)
      .cast<String>()
      .toList();
}
