import '../http.dart';
import 'models.dart';
import 'utils/crypto.dart';

Future<WyLyricInfo> wyGetLyric(int songId) async {
  final form = WyCrypto.eapi('/api/song/lyric/v1', {
    'id': songId,
    'cp': false,
    'tv': 0,
    'lv': 0,
    'rv': 0,
    'kv': 0,
    'yv': 0,
    'ytv': 0,
    'yrv': 0,
  });
  final resp = await HttpHelper.fetch(
    Uri.parse('https://interface3.music.163.com/eapi/song/lyric/v1'),
    method: 'POST',
    headers: {
      'Origin': 'https://music.163.com',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: Uri(queryParameters: form).query,
  );
  if (resp.statusCode != 200) {
    throw Exception('lyric failed ${resp.statusCode}');
  }
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) throw Exception('lyric code ${body['code']}');

  String? lrc = (body['lrc'] as Map?)?['lyric'] as String?;
  String? tlrc = (body['tlyric'] as Map?)?['lyric'] as String?;
  String? rlrc = (body['romalrc'] as Map?)?['lyric'] as String?;

  String fixTimeLabel(String? src) {
    if (src == null || src.isEmpty) return '';
    var s = src.replaceAllMapped(
      RegExp(r"\[(\d{2}):(\d{2}):(\d{2,3})]"),
      (m) => '[${m[1]}:${m[2]}.${m[3]}]',
    );
    return s;
  }

  lrc = fixTimeLabel(lrc);
  tlrc = fixTimeLabel(tlrc);
  rlrc = fixTimeLabel(rlrc);

  return WyLyricInfo(lyric: lrc, tlyric: tlrc, rlyric: rlrc, crlyric: '');
}
