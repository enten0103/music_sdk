import '../http.dart';
import '../utils.dart';
import 'models.dart';
import 'utils/crypto.dart';
import 'quality_detail.dart' as quality;

Future<WySearchResult> wySearchSongs(
  String keyword, {
  int page = 1,
  int limit = 30,
}) async {
  final data = {
    's': keyword,
    'type': 1,
    'limit': limit,
    'total': page == 1,
    'offset': limit * (page - 1),
  };
  final reqForm = WyCrypto.eapi('/api/cloudsearch/pc', data);
  final resp = await HttpHelper.fetch(
    Uri.parse('http://interface.music.163.com/eapi/batch'),
    method: 'POST',
    headers: {
      'Origin': 'https://music.163.com',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: Uri(queryParameters: reqForm).query,
  );
  if (resp.statusCode != 200) {
    throw Exception('search failed ${resp.statusCode}');
  }
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) throw Exception('search code ${body['code']}');
  final result = body['result'] as Map<String, dynamic>?;
  final songs = (result?['songs'] as List?)?.cast<Map<String, dynamic>>() ?? [];

  final list = <WySongBrief>[];
  for (final item in songs) {
    final brief = await _buildSongBriefFromSearchItem(item);
    if (brief != null) list.add(brief);
  }

  final total = (result?['songCount'] as num?)?.toInt() ?? 0;
  final allPage = (total == 0) ? 1 : ((total + limit - 1) ~/ limit);

  return WySearchResult(
    list: list,
    allPage: allPage,
    limit: limit,
    total: total,
  );
}

Future<WySongBrief?> _buildSongBriefFromSearchItem(
  Map<String, dynamic> item,
) async {
  final id = (item['id'] as num).toInt();
  final al = (item['al'] as Map?)?.cast<String, dynamic>();
  final ar = (item['ar'] as List?)?.cast<Map<String, dynamic>>();
  final dt = (item['dt'] as num?)?.toInt() ?? 0;

  final qTypes = await quality.wyGetQualityDetail(id);

  return WySongBrief(
    singer: formatSingerName(ar),
    name: item['name'] as String? ?? '',
    albumName: (al?['name'] as String?) ?? '',
    albumId: (al?['id'] as num?)?.toInt() ?? 0,
    source: 'wy',
    interval: formatPlayTime(dt / 1000),
    songmid: id,
    img: (al?['picUrl'] as String?) ?? '',
    types: qTypes,
    qualityMap: {for (final q in qTypes) q.type: q},
  );
}
