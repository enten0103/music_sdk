import 'dart:async';
import 'dart:math' as math;
import '../http.dart';
import '../utils.dart';
import 'models.dart';
import 'utils/crypto.dart';
import 'quality_detail.dart' as quality;

Future<WyPlaylistSearchResult> wySearchPlaylists(
  String keyword, {
  int page = 1,
  int limit = 30,
}) async {
  final data = {
    's': keyword,
    'type': 1000,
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
    throw Exception('playlist search failed ${resp.statusCode}');
  }
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) {
    throw Exception('playlist search code ${body['code']}');
  }
  final result = body['result'] as Map<String, dynamic>?;
  final playlists =
      (result?['playlists'] as List?)?.cast<Map<String, dynamic>>() ?? [];

  final list = playlists.map((p) {
    final creator = (p['creator'] as Map?)?.cast<String, dynamic>();
    return WyPlaylistBrief(
      id: (p['id'] as num).toInt(),
      name: (p['name'] as String?) ?? '',
      coverImgUrl: (p['coverImgUrl'] as String?) ?? '',
      trackCount: (p['trackCount'] as num?)?.toInt() ?? 0,
      playCount: (p['playCount'] as num?)?.toInt() ?? 0,
      creatorName: (creator?['nickname'] as String?) ?? '',
      description: (p['description'] as String?) ?? '',
    );
  }).toList();

  final total = (result?['playlistCount'] as num?)?.toInt() ?? 0;
  final allPage = (total == 0) ? 1 : ((total + limit - 1) ~/ limit);

  return WyPlaylistSearchResult(
    list: list,
    allPage: allPage,
    limit: limit,
    total: total,
    source: 'wy',
  );
}

Future<WyPlaylistSearchResult> wyListPlaylists({
  String order = 'hot',
  String tag = '全部',
  int page = 1,
  int limit = 30,
}) async {
  final form = WyCrypto.weapi({
    'cat': tag,
    'order': order,
    'limit': limit,
    'offset': limit * (page - 1),
    'total': true,
  });
  final resp = await HttpHelper.fetch(
    Uri.parse('https://music.163.com/weapi/playlist/list'),
    method: 'POST',
    headers: {
      'Origin': 'https://music.163.com',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: Uri(queryParameters: form).query,
  );
  if (resp.statusCode != 200) throw Exception('listPlaylists failed');
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) {
    throw Exception('listPlaylists code ${body['code']}');
  }

  final raw = (body['playlists'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  final list = raw.map((p) {
    final creator = (p['creator'] as Map?)?.cast<String, dynamic>();
    return WyPlaylistBrief(
      id: (p['id'] as num).toInt(),
      name: (p['name'] as String?) ?? '',
      coverImgUrl: (p['coverImgUrl'] as String?) ?? '',
      trackCount: (p['trackCount'] as num?)?.toInt() ?? 0,
      playCount: (p['playCount'] as num?)?.toInt() ?? 0,
      creatorName: (creator?['nickname'] as String?) ?? '',
      description: (p['description'] as String?) ?? '',
    );
  }).toList();

  final total = (body['total'] as num?)?.toInt() ?? list.length;
  final allPage = (total == 0) ? 1 : ((total + limit - 1) ~/ limit);

  return WyPlaylistSearchResult(
    list: list,
    allPage: allPage,
    limit: limit,
    total: total,
    source: 'wy',
  );
}

Future<List<WySongBrief>> wyGetPlaylistTracks(
  int playlistId, {
  int limit = 50,
}) async {
  final form = WyCrypto.weapi({'id': playlistId, 'n': 100000, 'p': 1});
  final resp = await HttpHelper.fetch(
    Uri.parse('https://music.163.com/weapi/v3/playlist/detail'),
    method: 'POST',
    headers: {
      'Origin': 'https://music.163.com',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: Uri(queryParameters: form).query,
  );
  if (resp.statusCode != 200) throw Exception('playlist detail failed');
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) {
    throw Exception('playlist detail code ${body['code']}');
  }
  final playlist = (body['playlist'] as Map?)?.cast<String, dynamic>();
  final trackIds =
      (playlist?['trackIds'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  final ids = <int>[];
  for (final t in trackIds) {
    final id = (t['id'] as num?)?.toInt();
    if (id != null) ids.add(id);
    if (ids.length >= limit) break;
  }
  if (ids.isEmpty) return [];
  return wyGetMusicDetails(ids);
}

/// 仅提取歌单中的歌曲 ID（最多返回 [limit] 个）
Future<List<int>> wyGetPlaylistTrackIds(
  int playlistId, {
  int limit = 50,
}) async {
  final form = WyCrypto.weapi({'id': playlistId, 'n': 100000, 'p': 1});
  final resp = await HttpHelper.fetch(
    Uri.parse('https://music.163.com/weapi/v3/playlist/detail'),
    method: 'POST',
    headers: {
      'Origin': 'https://music.163.com',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: Uri(queryParameters: form).query,
  );
  if (resp.statusCode != 200) throw Exception('playlist detail failed');
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) {
    throw Exception('playlist detail code ${body['code']}');
  }
  final playlist = (body['playlist'] as Map?)?.cast<String, dynamic>();
  final trackIds =
      (playlist?['trackIds'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  final ids = <int>[];
  for (final t in trackIds) {
    final id = (t['id'] as num?)?.toInt();
    if (id != null) ids.add(id);
    if (ids.length >= limit) break;
  }
  return ids;
}

/// 流式获取歌单曲目：分批请求详情并边返回边产出。
Stream<WySongBrief> wyGetPlaylistTracksStream(
  int playlistId, {
  int limit = 50,
  int batchSize = 100,
}) async* {
  if (batchSize <= 0) batchSize = 100;
  final ids = await wyGetPlaylistTrackIds(playlistId, limit: limit);
  for (int i = 0; i < ids.length; i += batchSize) {
    final end = math.min(i + batchSize, ids.length);
    final chunk = ids.sublist(i, end);
    final details = await wyGetMusicDetails(chunk);
    for (final s in details) {
      yield s;
    }
  }
}

Future<List<WySongBrief>> wyGetMusicDetails(List<int> ids) async {
  if (ids.isEmpty) return [];
  final form = WyCrypto.weapi({
    'c': '[${ids.map((e) => '{"id":$e}').join(',')}]',
    'ids': '[${ids.join(',')}]',
  });
  final resp = await HttpHelper.fetch(
    Uri.parse('https://music.163.com/weapi/v3/song/detail'),
    method: 'POST',
    headers: {
      'Origin': 'https://music.163.com',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: Uri(queryParameters: form).query,
  );
  if (resp.statusCode != 200) throw Exception('details failed');
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) throw Exception('details code ${body['code']}');
  final songs = (body['songs'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  final list = <WySongBrief>[];
  for (final item in songs) {
    final id = (item['id'] as num).toInt();
    final al = (item['al'] as Map?)?.cast<String, dynamic>();
    final ar = (item['ar'] as List?)?.cast<Map<String, dynamic>>();
    final dt = (item['dt'] as num?)?.toInt() ?? 0;
    final qTypes = await quality.wyGetQualityDetail(id);
    list.add(
      WySongBrief(
        singer: formatSingerName(ar),
        name: (item['name'] as String?) ?? '',
        albumName: (al?['name'] as String?) ?? '',
        albumId: (al?['id'] as num?)?.toInt() ?? 0,
        source: 'wy',
        interval: formatPlayTime(dt / 1000),
        songmid: id,
        img: (al?['picUrl'] as String?) ?? '',
        types: qTypes,
        qualityMap: {for (final t in qTypes) t.type: t},
      ),
    );
  }
  return list;
}

Future<List<WyTagGroup>> wyGetTagGroups() async {
  final resp = await HttpHelper.fetch(
    Uri.parse('https://music.163.com/weapi/playlist/catalogue'),
    method: 'POST',
    headers: {
      'Origin': 'https://music.163.com',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: Uri(queryParameters: WyCrypto.weapi({})).query,
  );
  if (resp.statusCode != 200) throw Exception('getTag failed');
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) throw Exception('getTag code ${body['code']}');
  final sub = (body['sub'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  final categories = (body['categories'] as Map).cast<String, dynamic>();

  final Map<String, List<WyTag>> subList = {};
  for (final item in sub) {
    final cat = '${item['category']}';
    subList.putIfAbsent(cat, () => []);
    final name = (item['name'] as String?) ?? '';
    subList[cat]!.add(WyTag(id: name, name: name));
  }

  final list = <WyTagGroup>[];
  for (final key in categories.keys) {
    final groupName = (categories[key] as String?) ?? key;
    list.add(WyTagGroup(name: groupName, list: subList[key] ?? const []));
  }
  return list;
}

Future<List<WyTag>> wyGetHotTags() async {
  final resp = await HttpHelper.fetch(
    Uri.parse('https://music.163.com/weapi/playlist/hottags'),
    method: 'POST',
    headers: {
      'Origin': 'https://music.163.com',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: Uri(queryParameters: WyCrypto.weapi({})).query,
  );
  if (resp.statusCode != 200) throw Exception('getHotTag failed');
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) throw Exception('getHotTag code ${body['code']}');
  final tags = (body['tags'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  return tags.map((item) {
    final name = (item['playlistTag'] as Map?)?['name'] as String? ?? '';
    return WyTag(id: name, name: name);
  }).toList();
}

Future<WyTags> wyGetTags() async {
  final groups = await wyGetTagGroups();
  final hot = await wyGetHotTags();
  return WyTags(tags: groups, hot: hot);
}
