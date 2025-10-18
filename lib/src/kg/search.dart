import '../http.dart';
import 'models.dart';

Future<KgSearchResult> kgSearchSongs(
  String keyword, {
  int page = 1,
  int limit = 30,
}) async {
  final uri = Uri.parse('https://songsearch.kugou.com/song_search_v2').replace(
    queryParameters: {
      'keyword': keyword,
      'page': '$page',
      'pagesize': '$limit',
      'platform': 'WebFilter',
      'format': 'json',
    },
  );
  final resp = await HttpHelper.fetch(
    uri,
    headers: {
      'Referer': 'https://www.kugou.com/',
      'Origin': 'https://www.kugou.com',
    },
  );
  if (resp.statusCode != 200) {
    throw Exception('kg search failed ${resp.statusCode}');
  }
  final body = (resp.body as Map?)?.cast<String, dynamic>() ?? {};
  final data = (body['data'] as Map?)?.cast<String, dynamic>() ?? {};
  final lists = (data['lists'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  final total = (data['total'] as num?)?.toInt() ?? lists.length;
  final items = <KgSongBrief>[];
  for (final it in lists) {
    final filehash = (it['FileHash'] as String?) ?? '';
    final songname = (it['SongName'] as String?) ?? '';
    final singername = (it['SingerName'] as String?) ?? '';
    final album = (it['AlbumName'] as String?) ?? '';
    final duration = (it['Duration'] as num?)?.toInt() ?? 0;
    if (filehash.isEmpty) continue;
    items.add(
      KgSongBrief(
        hash: filehash,
        name: _stripHtml(songname),
        artists: _splitArtists(singername),
        duration: duration,
        album: album,
        raw: it,
      ),
    );
  }
  return KgSearchResult(items: items, total: total, page: page, limit: limit);
}

String _stripHtml(String s) => s.replaceAll(RegExp(r'<[^>]+>'), '');
List<String> _splitArtists(String s) => s
    .split(RegExp(r'\s*&|、|,\s*'))
    .map((e) => e.trim())
    .where((e) => e.isNotEmpty)
    .toList();
