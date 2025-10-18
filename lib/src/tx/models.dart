class TxSongBrief {
  final int id; // QQ songid
  final String mid; // QQ songmid
  final String name;
  final List<String> artists;
  final int duration; // seconds
  final String album;
  final String albumMid;
  final Map<String, dynamic>? raw;

  TxSongBrief({
    required this.id,
    required this.mid,
    required this.name,
    required this.artists,
    required this.duration,
    required this.album,
    required this.albumMid,
    this.raw,
  });

  String get picUrl =>
      'https://y.gtimg.cn/music/photo_new/T002R300x300M000$albumMid.jpg';
}

class TxLyricInfo {
  final String lyric; // 原文歌词（可能为空字符串）
  final String? tlyric; // 翻译歌词（可能为 null）

  TxLyricInfo({required this.lyric, this.tlyric});
}

class TxSearchResult {
  final List<TxSongBrief> items;
  final int total;
  final int page;
  final int limit;

  TxSearchResult({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });
}

class TxPlaylistBrief {
  final String disstid; // 歌单ID（字符串）
  final String name;
  final String cover;
  final String creator;
  final int? trackCount;
  final int? playCount;

  TxPlaylistBrief({
    required this.disstid,
    required this.name,
    required this.cover,
    required this.creator,
    this.trackCount,
    this.playCount,
  });
}

class TxPlaylistSearchResult {
  final List<TxPlaylistBrief> items;
  final int total;
  final int page;
  final int limit;

  TxPlaylistSearchResult({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });
}

class TxTag {
  final String id;
  final String name;
  const TxTag({required this.id, required this.name});
}

class TxTagGroup {
  final String name;
  final List<TxTag> list;
  const TxTagGroup({required this.name, required this.list});
}

class TxTags {
  final List<TxTagGroup> tags;
  final List<TxTag> hot;
  final String source;
  const TxTags({required this.tags, required this.hot, this.source = 'tx'});
}
