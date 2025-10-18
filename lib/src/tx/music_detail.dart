import 'dart:convert';
import '../http.dart';
import 'utils/crypto.dart';
import 'models.dart';

Future<Map<String, dynamic>> txGetMusicInfo(String songMid) async {
  final list = await txGetMusicDetailsByMids([songMid]);
  if (list.isEmpty) return {'mid': songMid};
  final s = list.first;
  return {
    'id': s.id,
    'mid': s.mid,
    'name': s.name,
    'album': s.album,
    'albumMid': s.albumMid,
    'artists': s.artists,
    'duration': s.duration,
    'pic': s.picUrl,
    'page': 'https://y.qq.com/n/ryqq/songDetail/${s.mid}',
  };
}

Future<List<TxSongBrief>> txGetMusicDetailsByMids(List<String> mids) async {
  if (mids.isEmpty) return [];
  final payload = {
    'req_1': {
      'module': 'music.pf_song_detail_svr',
      'method': 'GetSongDetail',
      'param': {'song_mid': mids},
    },
  };
  final uri = Uri.parse('https://u.y.qq.com/cgi-bin/musicu.fcg');
  final bodyJson = jsonEncode(txBuildMusicuBody(payload));
  final resp = await HttpHelper.fetch(
    uri,
    method: 'POST',
    headers: const {
      'Content-Type': 'application/json',
      'Referer': 'https://y.qq.com/',
      'Origin': 'https://y.qq.com',
    },
    body: bodyJson,
  );
  final body = resp.body as Map<String, dynamic>;
  Map<String, dynamic>? req = body['req_1'] as Map<String, dynamic>?;
  req ??= body['songinfo'] as Map<String, dynamic>?;
  final data = (req?['data'] as Map<String, dynamic>?) ?? {};
  final list = (data['track_info'] as List? ?? data['songlist'] as List? ?? []);
  final items = <TxSongBrief>[];
  for (final it in list) {
    final m = it as Map<String, dynamic>;
    final singers = (m['singer'] as List? ?? [])
        .map((e) => (e as Map<String, dynamic>)['name'] as String)
        .toList();
    final album = (m['album'] as Map<String, dynamic>? ?? {});
    final file = (m['file'] as Map<String, dynamic>? ?? {});
    items.add(
      TxSongBrief(
        id: (m['id'] ?? 0) as int,
        mid: (m['mid'] ?? '') as String,
        name: (m['name'] ?? '') as String,
        artists: singers,
        duration: (m['interval'] ?? 0) as int,
        album: (album['name'] ?? '') as String,
        albumMid: (album['mid'] ?? '') as String,
        raw: {'track': m, 'file': file},
      ),
    );
  }
  return items;
}

String txGetPicByAlbumMid(String albumMid) {
  return 'https://y.gtimg.cn/music/photo_new/T002R300x300M000$albumMid.jpg';
}

String txGetMusicDetailPageUrl(String songMid) =>
    'https://y.qq.com/n/yqq/song/$songMid.html';
