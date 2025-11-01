import '../core/music_client.dart';
import '../core/models.dart';
import 'kg_client.dart';

class KgAdapter implements MusicClient {
  final KgClient _kg;
  KgAdapter(this._kg);

  @override
  MusicSource get source => MusicSource.kg;

  @override
  Future<SearchResultCommon<SongBriefCommon>> search(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) async {
    final r = await _kg.search(keyword, page: page, limit: limit);
    final items = r.items
        .map(
          (s) => SongBriefCommon(
            id: s.hash,
            name: s.name,
            artists: s.artists,
            album: s.album,
            picUrl: '',
            duration: Duration(seconds: s.duration),
            source: source,
          ),
        )
        .toList();
    return SearchResultCommon(
      items: items,
      total: r.total,
      page: page,
      limit: limit,
      source: source,
    );
  }

  @override
  Future<LyricInfoCommon> getLyric(String songIdOrMid) async {
    final l = await _kg.getLyricByHash(songIdOrMid);
    return LyricInfoCommon(lyric: l.lyric, tlyric: l.tlyric);
  }

  @override
  Future<SearchResultCommon<PlaylistBriefCommon>> searchPlaylists(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) async {
    final r = await _kg.searchPlaylists(keyword, page: page, limit: limit);
    final items = r.items
        .map(
          (p) => PlaylistBriefCommon(
            id: p.specialId,
            name: p.name,
            coverUrl: p.coverUrl,
            creator: p.creator,
            trackCount: p.trackCount,
            playCount: p.playCount,
            source: source,
          ),
        )
        .toList();
    return SearchResultCommon(
      items: items,
      total: r.total,
      page: page,
      limit: limit,
      source: source,
    );
  }

  @override
  Future<List<SongBriefCommon>> getPlaylistTracks(
    String playlistId, {
    int limit = 50,
  }) async {
    final list = await _kg.getPlaylistTracks(playlistId, limit: limit);
    return list
        .map(
          (s) => SongBriefCommon(
            id: s.hash,
            name: s.name,
            artists: s.artists,
            album: s.album,
            picUrl: '',
            duration: Duration(seconds: s.duration),
            source: source,
          ),
        )
        .toList();
  }

  @override
  Stream<SongBriefCommon> getPlaylistTracksStream(
    String playlistId, {
    int limit = 50,
    int batchSize = 100,
  }) async* {
    // 回退：一次性获取后逐条产出
    final list = await getPlaylistTracks(playlistId, limit: limit);
    for (final s in list) {
      yield s;
    }
  }

  @override
  Future<SearchResultCommon<PlaylistBriefCommon>> listPlaylists({
    String orderOrSort = 'hot',
    String? tag,
    int page = 1,
    int limit = 30,
  }) async {
    // KG 暂无广场/标签统一接口，这里返回空结果（调用方可根据 source 做条件展示）
    return SearchResultCommon(
      items: const [],
      total: 0,
      page: page,
      limit: limit,
      source: source,
    );
  }

  @override
  Future<TagsCommon> getTagsCommon() async {
    // 暂不支持，返回空对象
    return const TagsCommon(groups: [], hot: [], source: MusicSource.kg);
  }
}
