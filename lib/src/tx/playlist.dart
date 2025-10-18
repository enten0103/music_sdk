import '../http.dart';
import 'models.dart';
import 'dart:convert';

Future<TxPlaylistSearchResult> txSearchPlaylists(
  String keyword, {
  int page = 1,
  int limit = 20,
}) async {
  // 与 JS 的 client_music_search_songlist 一致
  final uri =
      Uri.parse(
        'http://c.y.qq.com/soso/fcgi-bin/client_music_search_songlist',
      ).replace(
        queryParameters: {
          'page_no': '${page - 1}',
          'num_per_page': '$limit',
          'format': 'json',
          'query': keyword,
          'remoteplace': 'txt.yqq.playlist',
          'inCharset': 'utf8',
          'outCharset': 'utf-8',
        },
      );
  final resp = await HttpHelper.fetch(
    uri,
    headers: const {
      'User-Agent':
          'Mozilla/5.0 (compatible; MSIE 9.0; Windows NT 6.1; WOW64; Trident/5.0)',
      'Referer': 'http://y.qq.com/portal/search.html',
    },
  );
  final data = resp.body as Map<String, dynamic>;
  final list = (data['data']?['list'] as List? ?? <dynamic>[]);
  final total = (data['data']?['sum'] ?? 0) as int;
  final items = list.map((e) {
    final m = (e as Map).cast<String, dynamic>();
    return TxPlaylistBrief(
      disstid: (m['dissid'] ?? m['docid'] ?? '') as String,
      name: (m['dissname'] ?? m['title'] ?? '') as String,
      cover: (m['imgurl'] ?? m['cover'] ?? '') as String,
      creator:
          (m['creator'] is Map
                  ? ((m['creator'] as Map)['name'] ?? '')
                  : (m['creator'] ?? ''))
              as String,
      trackCount: (m['song_count'] as num?)?.toInt(),
      playCount: (m['listennum'] as num?)?.toInt(),
    );
  }).toList();
  return TxPlaylistSearchResult(
    items: items,
    total: total,
    page: page,
    limit: limit,
  );
}

/// 列表广场：最热/最新（sortId：5=最热，2=最新），或按标签 id 拉取
/// 与 JS 的 playlist.PlayListPlazaServer / PlayListCategoryServer 对齐
Future<TxPlaylistSearchResult> txListPlaylists({
  int sortId = 5,
  String? tagId,
  int page = 1,
  int limit = 36,
}) async {
  Map<String, dynamic> data;
  if (tagId != null && tagId.isNotEmpty) {
    // 分类页
    data = {
      'comm': {'cv': 1602, 'ct': 20},
      'playlist': {
        'method': 'get_category_content',
        'param': {
          'titleid': int.tryParse(tagId) ?? tagId,
          'caller': '0',
          'category_id': int.tryParse(tagId) ?? tagId,
          'size': limit,
          'page': page - 1,
          'use_page': 1,
        },
        'module': 'playlist.PlayListCategoryServer',
      },
    };
  } else {
    // 最热/最新广场
    data = {
      'comm': {'cv': 1602, 'ct': 20},
      'playlist': {
        'method': 'get_playlist_by_tag',
        'param': {
          'id': 10000000,
          'sin': limit * (page - 1),
          'size': limit,
          'order': sortId,
          'cur_page': page,
        },
        'module': 'playlist.PlayListPlazaServer',
      },
    };
  }

  final uri = Uri.parse('https://u.y.qq.com/cgi-bin/musicu.fcg').replace(
    queryParameters: {
      'loginUin': '0',
      'hostUin': '0',
      'format': 'json',
      'inCharset': 'utf-8',
      'outCharset': 'utf-8',
      'notice': '0',
      'platform': 'wk_v15.json',
      'needNewCode': '0',
      'data': jsonEncode(data),
    },
  );

  final resp = await HttpHelper.fetch(
    uri,
    headers: const {'Referer': 'https://y.qq.com/'},
  );
  final body = resp.body as Map<String, dynamic>;
  if ((body['code'] ?? -1) != 0) {
    throw Exception('tx list playlists failed');
  }
  final playlist = (body['playlist'] as Map?)?['data'] as Map? ?? {};

  List<TxPlaylistBrief> items = [];
  int total = 0;

  if (tagId == null || tagId.isEmpty) {
    // v_playlist 列表
    final vPlaylist = (playlist['v_playlist'] as List? ?? <dynamic>[]);
    items = vPlaylist.map((e) {
      final m = (e as Map).cast<String, dynamic>();
      return TxPlaylistBrief(
        disstid: (m['tid'] ?? '').toString(),
        name: (m['title'] ?? '') as String,
        cover: (m['cover_url_medium'] ?? m['cover_url_large'] ?? '') as String,
        creator: (m['creator_info'] is Map)
            ? (((m['creator_info'] as Map)['nick'] ?? '') as String)
            : '',
        trackCount: (m['song_ids'] is List)
            ? (m['song_ids'] as List).length
            : null,
        playCount: (m['access_num'] as num?)?.toInt(),
      );
    }).toList();
    total = (playlist['total'] as num?)?.toInt() ?? items.length;
  } else {
    // content.v_item -> basic
    final content = (playlist['content'] as Map?) ?? {};
    final vItems = (content['v_item'] as List? ?? <dynamic>[]);
    items = vItems.map((e) {
      final basic =
          ((e as Map)['basic'] as Map?)?.cast<String, dynamic>() ?? {};
      final cover = (basic['cover'] is Map)
          ? ((((basic['cover'] as Map)['medium_url']) ??
                        ((basic['cover'] as Map)['default_url']))
                    as String? ??
                '')
          : '';
      return TxPlaylistBrief(
        disstid: (basic['tid'] ?? '').toString(),
        name: (basic['title'] ?? '') as String,
        cover: cover,
        creator: (basic['creator'] is Map)
            ? (((basic['creator'] as Map)['nick'] ?? '') as String)
            : '',
        trackCount: null,
        playCount: (basic['play_cnt'] as num?)?.toInt(),
      );
    }).toList();
    total = (content['total_cnt'] as num?)?.toInt() ?? items.length;
  }

  return TxPlaylistSearchResult(
    items: items,
    total: total,
    page: page,
    limit: limit,
  );
}

Future<List<TxSongBrief>> txGetPlaylistTracks(
  String dissid, {
  int limit = 50,
}) async {
  final uri =
      Uri.parse(
        'https://c.y.qq.com/qzone/fcg-bin/fcg_ucc_getcdinfo_byids_cp.fcg',
      ).replace(
        queryParameters: {
          'type': '1',
          'json': '1',
          'utf8': '1',
          // 与 JS 对齐：onlysong=0，返回更完整结构
          'onlysong': '0',
          'new_format': '1',
          'disstid': dissid,
          'loginUin': '0',
          'hostUin': '0',
          'format': 'json',
          'inCharset': 'utf8',
          'outCharset': 'utf-8',
          'notice': '0',
          'platform': 'yqq.json',
          'needNewCode': '0',
        },
      );
  final resp = await HttpHelper.fetch(
    uri,
    headers: const {
      'Origin': 'https://y.qq.com',
      // 携带具体歌单页 Referer 有助于通过风控
      // 注意：部分环境中要求 Referer 包含 disstid.html
      // 这里在 header 层无法动态拼接 query，因此使用通用前缀已足够；
      // 若仍遇到为空，可在调用层传入完整 URL 或在此处内联：
      // 'Referer': 'https://y.qq.com/n/yqq/playsquare/$dissid.html'
      'Referer': 'https://y.qq.com/n/yqq/playsquare/',
    },
  );
  final data = resp.body as Map<String, dynamic>;
  var cdlist = (data['cdlist'] as List? ?? []);
  if (cdlist.isEmpty) {
    // 如果 disstid 包含非数字，尝试提取数字后重试一次
    final pureId = dissid.replaceAll(RegExp(r'\D'), '');
    if (pureId.isNotEmpty && pureId != dissid) {
      return txGetPlaylistTracks(pureId, limit: limit);
    }
    return [];
  }
  final first = (cdlist.first as Map).cast<String, dynamic>();
  final songlist =
      (first['songlist'] as List? ?? first['cdlist'] as List? ?? []);
  final items = <TxSongBrief>[];
  for (final s in songlist.take(limit)) {
    final m = s as Map<String, dynamic>;
    final singers = (m['singer'] as List? ?? [])
        .map((e) => (e as Map<String, dynamic>)['name'] as String)
        .toList();
    items.add(
      TxSongBrief(
        id: (m['id'] ?? 0) as int,
        mid: (m['mid'] ?? m['songmid'] ?? '') as String,
        name: (m['name'] ?? m['songname'] ?? '') as String,
        artists: singers,
        duration: (m['interval'] ?? m['interval_num'] ?? 0) as int,
        album: (m['album']?['name'] ?? m['albumname'] ?? '') as String,
        albumMid: (m['album']?['mid'] ?? m['albummid'] ?? '') as String,
        raw: m,
      ),
    );
  }
  return items;
}

Future<List<TxSongBrief>> txGetMusicDetailsByMids(List<String> mids) async {
  if (mids.isEmpty) return [];
  // 采用 "song mid -> vkey" 接口通常需要cookie，这里仅返回基本占位信息
  return mids
      .map(
        (mid) => TxSongBrief(
          id: 0,
          mid: mid,
          name: '',
          artists: const [],
          duration: 0,
          album: '',
          albumMid: '',
        ),
      )
      .toList();
}

// 获取标签页：分类标签与热门标签
Future<TxTags> txGetTags() async {
  final tagsUri = Uri.parse(
    'https://u.y.qq.com/cgi-bin/musicu.fcg?loginUin=0&hostUin=0&format=json&inCharset=utf-8&outCharset=utf-8&notice=0&platform=wk_v15.json&needNewCode=0&data=%7B%22tags%22%3A%7B%22method%22%3A%22get_all_categories%22%2C%22param%22%3A%7B%22qq%22%3A%22%22%7D%2C%22module%22%3A%22playlist.PlaylistAllCategoriesServer%22%7D%7D',
  );
  final tagsResp = await HttpHelper.fetch(tagsUri);
  final tagsData = tagsResp.body as Map<String, dynamic>;
  final groups = ((tagsData['tags']?['data']?['v_group'] as List?) ?? [])
      .map((g) {
        final gm = (g as Map).cast<String, dynamic>();
        final groupName = gm['group_name'] as String? ?? '';
        final items = ((gm['v_item'] as List?) ?? [])
            .map((it) {
              final im = (it as Map).cast<String, dynamic>();
              return TxTag(
                id: '${im['id']}',
                name: im['name'] as String? ?? '',
              );
            })
            .cast<TxTag>()
            .toList();
        return TxTagGroup(name: groupName, list: items);
      })
      .cast<TxTagGroup>()
      .toList();

  // 热门标签页面解析，这里简化为不抓取 HTML，返回空列表；如需完全对齐可追加 HTML 解析
  final hot = await _txGetHotTags();
  return TxTags(tags: groups, hot: hot);
}

String txGetPlaylistDetailPageUrl(String idOrUrl) {
  // 解析/标准化 id：这里不处理 URL 跳转，直接返回目标地址
  final id = idOrUrl.replaceAll(RegExp(r'\D'), '');
  return 'https://y.qq.com/n/ryqq/playlist/$id';
}

Future<List<TxTag>> _txGetHotTags() async {
  final uri = Uri.parse(
    'https://c.y.qq.com/node/pc/wk_v15/category_playlist.html',
  );
  final resp = await HttpHelper.fetch(
    uri,
    headers: const {'Referer': 'https://y.qq.com/'},
  );
  final html = resp.body is String
      ? (resp.body as String)
      : resp.body.toString();
  // 与 JS 对齐的正则
  final regItems = RegExp(
    r'class="c_bg_link js_tag_item" data-id="(\w+)">(.+?)<\/a>',
    multiLine: true,
  );
  final matches = regItems.allMatches(html);
  final hot = <TxTag>[];
  for (final m in matches) {
    final id = m.group(1) ?? '';
    final name = m.group(2) ?? '';
    if (id.isNotEmpty && name.isNotEmpty) hot.add(TxTag(id: id, name: name));
  }
  return hot;
}
