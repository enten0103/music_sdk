import 'models.dart';
import 'search.dart' as search_mod;
import 'lyric.dart' as lyric_mod;
import 'playlist.dart' as playlist_mod;

class KgClient {
  KgClient();

  Future<KgSearchResult> search(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) => search_mod.kgSearchSongs(keyword, page: page, limit: limit);

  Future<KgLyricInfo> getLyricByHash(String fileHash) =>
      lyric_mod.kgGetLyricByHash(fileHash);

  Future<KgPlaylistSearchResult> searchPlaylists(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) => playlist_mod.kgSearchPlaylists(keyword, page: page, limit: limit);

  Future<List<KgSongBrief>> getPlaylistTracks(
    String specialId, {
    int limit = 50,
  }) => playlist_mod.kgGetPlaylistTracks(specialId, limit: limit);
}
