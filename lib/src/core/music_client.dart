import 'models.dart';
// 为静态工厂方法引入适配器与具体客户端
import '../wy/wy_client.dart';
import '../wy/wy_adapter.dart';
import '../tx/tx_client.dart';
import '../tx/tx_adapter.dart';

abstract class MusicClient {
  MusicSource get source;

  /// 获取一个使用“网易云”实现的 MusicClient
  static MusicClient wy() => WyAdapter(WyClient());

  /// 获取一个使用“QQ 音乐”实现的 MusicClient
  static MusicClient tx() => TxAdapter(TxClient());

  Future<SearchResultCommon<SongBriefCommon>> search(
    String keyword, {
    int page = 1,
    int limit = 30,
  });

  Future<LyricInfoCommon> getLyric(String songIdOrMid);

  Future<SearchResultCommon<PlaylistBriefCommon>> searchPlaylists(
    String keyword, {
    int page = 1,
    int limit = 30,
  });

  Future<List<SongBriefCommon>> getPlaylistTracks(
    String playlistId, {
    int limit = 50,
  });
}
