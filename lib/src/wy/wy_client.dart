import 'models.dart';
import 'search.dart' as search_mod;
import 'playlist.dart' as playlist_mod;
import 'quality_detail.dart' as quality_mod;
import 'lyric.dart' as lyric_mod;
import 'hot_search.dart' as hot_mod;
import 'tip_search.dart' as tip_mod;
import 'music_detail.dart' as md_mod;

class WyClient {
  WyClient();

  // reserved for future batch APIs

  Future<WySearchResult> search(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) => search_mod.wySearchSongs(keyword, page: page, limit: limit);

  /// 搜索歌单（type=1000）
  Future<WyPlaylistSearchResult> searchPlaylists(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) => playlist_mod.wySearchPlaylists(keyword, page: page, limit: limit);

  /// 最热/最新歌单列表（委托到模块）

  // helper moved into search.dart

  Future<WyQualityInfo> getQualityDetail(int id) async =>
      WyQualityInfo(await quality_mod.wyGetQualityDetail(id));

  Future<WyLyricInfo> getLyric(int songId) => lyric_mod.wyGetLyric(songId);

  Future<List<String>> hotSearch() => hot_mod.wyHotSearch();

  Future<List<String>> tipSearch(String keyword) =>
      tip_mod.wyTipSearch(keyword);

  // Additional helpers to match .agent wy/index.js behaviors
  Future<Map<String, dynamic>> getMusicInfo(int songId) =>
      md_mod.wyGetMusicInfo(songId);

  Future<String> getPic(int songId) => md_mod.wyGetPic(songId);

  String getMusicDetailPageUrl(int songId) =>
      md_mod.wyGetMusicDetailPageUrl(songId);

  Future<List<WySongBrief>> getMusicDetails(List<int> ids) =>
      playlist_mod.wyGetMusicDetails(ids);

  /// 获取歌单内曲目（返回简要歌曲信息，包含音质）
  Future<List<WySongBrief>> getPlaylistTracks(
    int playlistId, {
    int limit = 50,
  }) => playlist_mod.wyGetPlaylistTracks(playlistId, limit: limit);

  /// 流式获取歌单内曲目（按批次边请求边产出）
  Stream<WySongBrief> getPlaylistTracksStream(
    int playlistId, {
    int limit = 50,
    int batchSize = 100,
  }) => playlist_mod.wyGetPlaylistTracksStream(
    playlistId,
    limit: limit,
    batchSize: batchSize,
  );

  Future<WyPlaylistSearchResult> listPlaylists({
    String order = 'hot',
    String tag = '全部',
    int page = 1,
    int limit = 30,
  }) => playlist_mod.wyListPlaylists(
    order: order,
    tag: tag,
    page: page,
    limit: limit,
  );

  // 标签相关
  Future<List<WyTagGroup>> getTagGroups() => playlist_mod.wyGetTagGroups();
  Future<List<WyTag>> getHotTags() => playlist_mod.wyGetHotTags();
  Future<WyTags> getTags() => playlist_mod.wyGetTags();
}

// no private types exposed in public API
