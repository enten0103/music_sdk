import '../core/music_client.dart';
import '../core/models.dart';
import 'tx_client.dart';

class TxAdapter implements MusicClient {
  final TxClient _tx;
  TxAdapter(this._tx);

  @override
  MusicSource get source => MusicSource.tx;

  @override
  Future<SearchResultCommon<SongBriefCommon>> search(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) async {
    final r = await _tx.search(keyword, page: page, limit: limit);
    final items = r.items
        .map(
          (s) => SongBriefCommon(
            id: s.mid,
            name: s.name,
            artists: s.artists,
            album: s.album,
            picUrl: s.picUrl,
            duration: Duration(seconds: s.duration),
            source: MusicSource.tx,
          ),
        )
        .toList();
    return SearchResultCommon(
      items: items,
      total: r.total,
      page: page,
      limit: limit,
      source: MusicSource.tx,
    );
  }

  @override
  Future<LyricInfoCommon> getLyric(String songIdOrMid) async {
    final l = await _tx.getLyric(songIdOrMid);
    return LyricInfoCommon(lyric: l.lyric, tlyric: l.tlyric);
  }

  @override
  Future<SearchResultCommon<PlaylistBriefCommon>> searchPlaylists(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) async {
    final r = await _tx.searchPlaylists(keyword, page: page, limit: limit);
    final items = r.items
        .map(
          (p) => PlaylistBriefCommon(
            id: p.disstid,
            name: p.name,
            coverUrl: p.cover,
            creator: p.creator,
            trackCount: p.trackCount,
            playCount: p.playCount,
            source: MusicSource.tx,
          ),
        )
        .toList();
    return SearchResultCommon(
      items: items,
      total: r.total,
      page: page,
      limit: limit,
      source: MusicSource.tx,
    );
  }

  @override
  Future<List<SongBriefCommon>> getPlaylistTracks(
    String playlistId, {
    int limit = 50,
  }) async {
    final list = await _tx.getPlaylistTracks(playlistId, limit: limit);
    return list
        .map(
          (s) => SongBriefCommon(
            id: s.mid,
            name: s.name,
            artists: s.artists,
            album: s.album,
            picUrl: s.picUrl,
            duration: Duration(seconds: s.duration),
            source: MusicSource.tx,
          ),
        )
        .toList();
  }
}
