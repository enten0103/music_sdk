import '../http.dart';
import 'utils/crypto.dart';

Future<Map<String, dynamic>> wyGetMusicInfo(int songId) async {
  final form = WyCrypto.weapi({'c': '[{"id":$songId}]', 'ids': '[$songId]'});
  final resp = await HttpHelper.fetch(
    Uri.parse('https://music.163.com/weapi/v3/song/detail'),
    method: 'POST',
    headers: {
      'Origin': 'https://music.163.com',
      'Referer': 'https://music.163.com/song?id=$songId',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: Uri(queryParameters: form).query,
  );
  if (resp.statusCode != 200) throw Exception('musicInfo failed');
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) throw Exception('musicInfo code ${body['code']}');
  final songs = (body['songs'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  if (songs.isEmpty) throw Exception('musicInfo not found');
  return songs.first;
}

Future<String> wyGetPic(int songId) async {
  final info = await wyGetMusicInfo(songId);
  final al = (info['al'] as Map?)?.cast<String, dynamic>();
  return (al?['picUrl'] as String?) ?? '';
}

String wyGetMusicDetailPageUrl(int songId) =>
    'https://music.163.com/#/song?id=$songId';
