import '../http.dart';
import '../utils.dart';
import 'utils/crypto.dart';

Future<List<String>> wyTipSearch(String keyword) async {
  final form = WyCrypto.weapi({'s': keyword});
  final resp = await HttpHelper.fetch(
    Uri.parse('https://music.163.com/weapi/search/suggest/web'),
    method: 'POST',
    headers: {
      'Referer': 'https://music.163.com/',
      'Origin': 'https://music.163.com/',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: Uri(queryParameters: form).query,
  );
  if (resp.statusCode != 200) throw Exception('tipSearch failed');
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) throw Exception('tipSearch code ${body['code']}');
  final result = (body['result'] as Map?)?.cast<String, dynamic>();
  final songs = (result?['songs'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  return songs
      .map(
        (info) =>
            '${info['name']} - ${formatSingerName((info['artists'] as List?)?.cast<Map<String, dynamic>>(), nameKey: 'name')})',
      )
      .toList();
}
