import '../core/music_client.dart';
import '../core/models.dart';
import 'wy_client.dart';

class WyAdapter implements MusicClient {
  final WyClient _wy;
  WyAdapter(this._wy);

  @override
  MusicSource get source => MusicSource.wy;

  @override
  Future<SearchResultCommon<SongBriefCommon>> search(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) async {
    final r = await _wy.search(keyword, page: page, limit: limit);
    final items = r.list
        .map(
          (s) => SongBriefCommon(
            id: s.songmid.toString(),
            name: s.name,
            artists: s.singer.split('/'),
            album: s.albumName,
            picUrl: s.img,
            duration: _parseInterval(s.interval),
            source: MusicSource.wy,
          ),
        )
        .toList();
    return SearchResultCommon(
      items: items,
      total: r.total,
      page: page,
      limit: limit,
      source: MusicSource.wy,
    );
  }

  @override
  Future<LyricInfoCommon> getLyric(String songIdOrMid) async {
    final id = int.tryParse(songIdOrMid) ?? 0;
    final l = await _wy.getLyric(id);
    return LyricInfoCommon(
      lyric: l.lyric,
      tlyric: l.tlyric.isEmpty ? null : l.tlyric,
    );
  }

  @override
  Future<SearchResultCommon<PlaylistBriefCommon>> searchPlaylists(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) async {
    final r = await _wy.searchPlaylists(keyword, page: page, limit: limit);
    final items = r.list
        .map(
          (p) => PlaylistBriefCommon(
            id: p.id.toString(),
            name: p.name,
            coverUrl: p.coverImgUrl,
            creator: p.creatorName,
            trackCount: p.trackCount,
            playCount: p.playCount,
            source: MusicSource.wy,
          ),
        )
        .toList();
    return SearchResultCommon(
      items: items,
      total: r.total,
      page: page,
      limit: limit,
      source: MusicSource.wy,
    );
  }

  @override
  Future<List<SongBriefCommon>> getPlaylistTracks(
    String playlistId, {
    int limit = 50,
  }) async {
    final id = int.tryParse(playlistId) ?? 0;
    final list = await _wy.getPlaylistTracks(id, limit: limit);
    return list
        .map(
          (s) => SongBriefCommon(
            id: s.songmid.toString(),
            name: s.name,
            artists: s.singer.split('/'),
            album: s.albumName,
            picUrl: s.img,
            duration: _parseInterval(s.interval),
            source: MusicSource.wy,
          ),
        )
        .toList();
  }

  // 额外提供：流式获取歌单曲目，仅在 WyAdapter 可用
  @override
  Stream<SongBriefCommon> getPlaylistTracksStream(
    String playlistId, {
    int limit = 50,
    int batchSize = 100,
  }) async* {
    final id = int.tryParse(playlistId) ?? 0;
    await for (final s in _wy.getPlaylistTracksStream(
      id,
      limit: limit,
      batchSize: batchSize,
    )) {
      yield SongBriefCommon(
        id: s.songmid.toString(),
        name: s.name,
        artists: s.singer.split('/'),
        album: s.albumName,
        picUrl: s.img,
        duration: _parseInterval(s.interval),
        source: MusicSource.wy,
      );
    }
  }

  Duration _parseInterval(String mmss) {
    final parts = mmss.split(':');
    if (parts.length != 2) return Duration.zero;
    final m = int.tryParse(parts[0]) ?? 0;
    final s = int.tryParse(parts[1]) ?? 0;
    return Duration(minutes: m, seconds: s);
  }

  @override
  Future<SearchResultCommon<PlaylistBriefCommon>> listPlaylists({
    String orderOrSort = 'hot',
    String? tag,
    int page = 1,
    int limit = 30,
  }) async {
    final r = await _wy.listPlaylists(
      order: orderOrSort,
      tag: tag ?? '全部',
      page: page,
      limit: limit,
    );
    final items = r.list
        .map(
          (p) => PlaylistBriefCommon(
            id: p.id.toString(),
            name: p.name,
            coverUrl: p.coverImgUrl,
            creator: p.creatorName,
            trackCount: p.trackCount,
            playCount: p.playCount,
            source: MusicSource.wy,
          ),
        )
        .toList();
    return SearchResultCommon(
      items: items,
      total: r.total,
      page: page,
      limit: limit,
      source: MusicSource.wy,
    );
  }

  @override
  Future<TagsCommon> getTagsCommon() async {
    final tags = await _wy.getTags();
    final groups = tags.tags
        .map(
          (g) => TagGroupCommon(
            name: g.name,
            list: g.list.map((t) => TagCommon(id: t.id, name: t.name)).toList(),
          ),
        )
        .toList();
    final hot = tags.hot.map((t) => TagCommon(id: t.id, name: t.name)).toList();
    return TagsCommon(groups: groups, hot: hot, source: MusicSource.wy);
  }
}
