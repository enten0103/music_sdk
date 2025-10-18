import '../http.dart';
import 'utils/crypto.dart';

Future<List<String>> wyHotSearch() async {
  final form = WyCrypto.eapi('/api/search/chart/detail', {
    'id': 'HOT_SEARCH_SONG#@#',
  });
  final resp = await HttpHelper.fetch(
    Uri.parse('http://interface.music.163.com/eapi/batch'),
    method: 'POST',
    headers: {
      'Origin': 'https://music.163.com',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: Uri(queryParameters: form).query,
  );
  if (resp.statusCode != 200) throw Exception('hotSearch failed');
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) throw Exception('hotSearch code ${body['code']}');
  final list =
      ((body['data'] as Map?)?['itemList'] as List?)
          ?.cast<Map<String, dynamic>>() ??
      [];
  return list
      .map((e) => e['searchWord']?.toString() ?? '')
      .where((e) => e.isNotEmpty)
      .toList();
}
