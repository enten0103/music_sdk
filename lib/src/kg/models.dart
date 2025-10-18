class KgSongBrief {
  final String hash; // Kugou FileHash 作为唯一标识
  final String name;
  final List<String> artists;
  final int duration; // seconds
  final String album;
  final Map<String, dynamic>? raw;

  const KgSongBrief({
    required this.hash,
    required this.name,
    required this.artists,
    required this.duration,
    required this.album,
    this.raw,
  });
}

class KgLyricInfo {
  final String lyric; // LRC 文本（若无法获取则可能为空）
  final String? tlyric; // Kugou 通常不提供翻译，保留字段以对齐接口
  const KgLyricInfo({required this.lyric, this.tlyric});
}

class KgSearchResult {
  final List<KgSongBrief> items;
  final int total;
  final int page;
  final int limit;
  const KgSearchResult({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });
}

class KgPlaylistBrief {
  final String specialId;
  final String name;
  final String coverUrl;
  final String? creator;
  final int? trackCount;
  final int? playCount;
  const KgPlaylistBrief({
    required this.specialId,
    required this.name,
    required this.coverUrl,
    this.creator,
    this.trackCount,
    this.playCount,
  });
}

class KgPlaylistSearchResult {
  final List<KgPlaylistBrief> items;
  final int total;
  final int page;
  final int limit;
  const KgPlaylistSearchResult({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });
}
