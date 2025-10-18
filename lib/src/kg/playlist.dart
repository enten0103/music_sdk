import '../http.dart';
import 'models.dart';

// 简易：使用 kugou 专题搜索接口（可能会变动），优先保证示例可用
Future<KgPlaylistSearchResult> kgSearchPlaylists(
  String keyword, {
  int page = 1,
  int limit = 30,
}) async {
  final uri = Uri.parse('https://msearch.kugou.com/api/v3/search/special')
      .replace(
        queryParameters: {
          'keyword': keyword,
          'page': '$page',
          'pagesize': '$limit',
          'platform': 'android',
          'format': 'json',
        },
      );
  final resp = await HttpHelper.fetch(
    uri,
    headers: {'Referer': 'https://www.kugou.com/'},
  );
  if (resp.statusCode != 200) throw Exception('kg playlist search failed');
  final body = (resp.body as Map?)?.cast<String, dynamic>() ?? {};
  final data = (body['data'] as Map?)?.cast<String, dynamic>() ?? {};
  final lists = (data['info'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  final total = (data['total'] as num?)?.toInt() ?? lists.length;
  final items = <KgPlaylistBrief>[];
  for (final it in lists) {
    final spId = (it['specialid'] as num?)?.toInt().toString() ?? '';
    if (spId.isEmpty) continue;
    final name = (it['specialname'] as String?) ?? '';
    final cover = (it['imgurl'] as String?) ?? '';
    final count = (it['songcount'] as num?)?.toInt();
    final play = (it['playcount'] as num?)?.toInt();
    items.add(
      KgPlaylistBrief(
        specialId: spId,
        name: name,
        coverUrl: _fixCoverUrl(cover),
        creator: null,
        trackCount: count,
        playCount: play,
      ),
    );
  }
  return KgPlaylistSearchResult(
    items: items,
    total: total,
    page: page,
    limit: limit,
  );
}

String _fixCoverUrl(String url) {
  // 部分返回形如 {size}/hash.jpg，需要替换尺寸
  return url.replaceAll('{size}', '240');
}

Future<List<KgSongBrief>> kgGetPlaylistTracks(
  String specialId, {
  int limit = 50,
}) async {
  // 使用专题详情接口
  final uri = Uri.parse(
    'https://m.kugou.com/plist/list',
  ).replace(queryParameters: {'specialid': specialId, 'json': 'true'});
  final resp = await HttpHelper.fetch(
    uri,
    headers: {'Referer': 'https://m.kugou.com/'},
  );
  if (resp.statusCode != 200) throw Exception('kg playlist detail failed');
  final body = (resp.body as Map?)?.cast<String, dynamic>() ?? {};
  final list = (body['list'] as Map?)?.cast<String, dynamic>() ?? {};
  final songs = (list['list'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  final items = <KgSongBrief>[];
  for (final s in songs) {
    final hash = (s['hash'] as String?) ?? (s['FileHash'] as String?) ?? '';
    if (hash.isEmpty) continue;
    final name = (s['filename'] as String?) ?? (s['SongName'] as String?) ?? '';
    final singer =
        (s['singername'] as String?) ?? (s['SingerName'] as String?) ?? '';
    final album =
        (s['album_name'] as String?) ?? (s['AlbumName'] as String?) ?? '';
    final duration =
        (s['duration'] as num?)?.toInt() ??
        (s['Duration'] as num?)?.toInt() ??
        0;
    items.add(
      KgSongBrief(
        hash: hash,
        name: _stripHtml(name),
        artists: _splitArtists(singer),
        duration: duration,
        album: album,
        raw: s,
      ),
    );
    if (items.length >= limit) break;
  }
  return items;
}

String _stripHtml(String s) => s.replaceAll(RegExp(r'<[^>]+>'), '');
List<String> _splitArtists(String s) => s
    .split(RegExp(r'\s*&|、|,\s*'))
    .map((e) => e.trim())
    .where((e) => e.isNotEmpty)
    .toList();
