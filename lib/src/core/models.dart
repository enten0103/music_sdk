enum MusicSource { wy, tx }

class SongBriefCommon {
  final String id; // 统一用字符串表示（便于兼容 wy int 与 tx mid）
  final String name;
  final List<String> artists;
  final String album;
  final String picUrl;
  final Duration duration;
  final MusicSource source;

  const SongBriefCommon({
    required this.id,
    required this.name,
    required this.artists,
    required this.album,
    required this.picUrl,
    required this.duration,
    required this.source,
  });
}

class LyricInfoCommon {
  final String lyric;
  final String? tlyric;
  const LyricInfoCommon({required this.lyric, this.tlyric});
}

class PlaylistBriefCommon {
  final String id;
  final String name;
  final String coverUrl;
  final String? creator;
  final int? trackCount;
  final int? playCount;
  final MusicSource source;

  const PlaylistBriefCommon({
    required this.id,
    required this.name,
    required this.coverUrl,
    required this.source,
    this.creator,
    this.trackCount,
    this.playCount,
  });
}

class SearchResultCommon<T> {
  final List<T> items;
  final int total;
  final int page;
  final int limit;
  final MusicSource source;
  const SearchResultCommon({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.source,
  });
}
