import 'dart:async';
import 'models.dart';
// 为静态工厂方法引入适配器与具体客户端
import '../wy/wy_client.dart';
import '../wy/wy_adapter.dart';
import '../tx/tx_client.dart';
import '../tx/tx_adapter.dart';
import '../kg/kg_client.dart';
import '../kg/kg_adapter.dart';

abstract class MusicClient {
  MusicSource get source;

  /// 获取一个使用“网易云”实现的 MusicClient
  static MusicClient wy() => WyAdapter(WyClient());

  /// 获取一个使用“QQ 音乐”实现的 MusicClient
  static MusicClient tx() => TxAdapter(TxClient());

  /// 获取一个使用“酷狗音乐”实现的 MusicClient（实验性：当前仅实现搜索/歌词）
  static MusicClient kg() => KgAdapter(KgClient());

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

  /// 流式获取歌单曲目：
  /// - wy：真实流式，按批次从详情接口获取并逐条产出；
  /// - 其它来源（tx/kg 等）：回退为一次性获取后逐条产出。
  Stream<SongBriefCommon> getPlaylistTracksStream(
    String playlistId, {
    int limit = 50,
    int batchSize = 100,
  });

  // 统一的“歌单广场/标签”能力（若来源不支持，可抛 UnsupportedError 或返回空）
  Future<SearchResultCommon<PlaylistBriefCommon>> listPlaylists({
    // wy: order='hot'|'new'; tx: sortId=5(最热)/2(最新)
    String orderOrSort = 'hot',
    // wy: tagName; tx: tagId
    String? tag,
    int page = 1,
    int limit = 30,
  });

  Future<TagsCommon> getTagsCommon();
}
