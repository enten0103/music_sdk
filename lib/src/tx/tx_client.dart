import 'models.dart';
import 'search.dart' as search_mod;
import 'lyric.dart' as lyric_mod;
import 'playlist.dart' as playlist_mod;
import 'hot_search.dart' as hot_mod;
import 'tip_search.dart' as tip_mod;
import 'music_detail.dart' as md_mod;

class TxClient {
  TxClient();

  Future<TxSearchResult> search(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) => search_mod.txSearchSongsMusicu(keyword, page: page, limit: limit);

  Future<TxLyricInfo> getLyric(String songMid) => lyric_mod.txGetLyric(songMid);

  Future<Map<String, dynamic>> getMusicInfo(String songMid) =>
      md_mod.txGetMusicInfo(songMid);

  String getPicByAlbumMid(String albumMid) =>
      md_mod.txGetPicByAlbumMid(albumMid);

  Future<TxPlaylistSearchResult> searchPlaylists(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) => playlist_mod.txSearchPlaylists(keyword, page: page, limit: limit);

  /// 使用 musicu 的搜索
  Future<TxSearchResult> searchMusicu(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) => search_mod.txSearchSongsMusicu(keyword, page: page, limit: limit);

  Future<List<TxSongBrief>> getPlaylistTracks(
    String dissid, {
    int limit = 50,
  }) => playlist_mod.txGetPlaylistTracks(dissid, limit: limit);

  // 标签（分组 + 热门）
  Future<TxTags> getTags() => playlist_mod.txGetTags();

  // 歌单详情页 URL（便于外部跳转）
  String getPlaylistDetailPageUrl(String idOrUrl) =>
      playlist_mod.txGetPlaylistDetailPageUrl(idOrUrl);

  Future<List<TxSongBrief>> getMusicDetailsByMids(List<String> mids) =>
      md_mod.txGetMusicDetailsByMids(mids);

  String getMusicDetailPageUrl(String songMid) =>
      md_mod.txGetMusicDetailPageUrl(songMid);

  Future<List<String>> hotSearch() => hot_mod.txHotSearch();
  Future<List<String>> tipSearch(String keyword) =>
      tip_mod.txTipSearch(keyword);

  // 新增：歌单广场（最新/最热 或 分类）
  Future<TxPlaylistSearchResult> listPlaylists({
    int sortId = 5,
    String? tagId,
    int page = 1,
    int limit = 36,
  }) => playlist_mod.txListPlaylists(
    sortId: sortId,
    tagId: tagId,
    page: page,
    limit: limit,
  );
}
