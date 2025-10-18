class WySongBrief {
  final String singer;
  final String name;
  final String albumName;
  final int albumId;
  final String source;
  final String interval; // mm:ss
  final int songmid; // id
  final String img;
  final List<WyQuality> types;
  final Map<String, WyQuality> qualityMap;

  WySongBrief({
    required this.singer,
    required this.name,
    required this.albumName,
    required this.albumId,
    required this.source,
    required this.interval,
    required this.songmid,
    required this.img,
    required this.types,
    required this.qualityMap,
  });
}

class WyQuality {
  final String type; // 128k/320k/flac/hires/master/atmos/dolby
  final String size; // formatted
  WyQuality({required this.type, required this.size});
}

class WyQualityInfo {
  final List<WyQuality> types;
  const WyQualityInfo(this.types);
  const WyQualityInfo.empty() : types = const [];
}

class WyLyricInfo {
  final String lyric;
  final String tlyric;
  final String rlyric;
  final String crlyric;
  WyLyricInfo({
    this.lyric = '',
    this.tlyric = '',
    this.rlyric = '',
    this.crlyric = '',
  });
}

class WySearchResult {
  final List<WySongBrief> list;
  final int allPage;
  final int limit;
  final int total;
  final String source;
  WySearchResult({
    required this.list,
    required this.allPage,
    required this.limit,
    required this.total,
    this.source = 'wy',
  });
}

class WyPlaylistBrief {
  final int id;
  final String name;
  final String coverImgUrl;
  final int trackCount;
  final int playCount;
  final String creatorName;
  final String description;

  WyPlaylistBrief({
    required this.id,
    required this.name,
    required this.coverImgUrl,
    required this.trackCount,
    required this.playCount,
    required this.creatorName,
    required this.description,
  });
}

class WyPlaylistSearchResult {
  final List<WyPlaylistBrief> list;
  final int allPage;
  final int limit;
  final int total;
  final String source;
  WyPlaylistSearchResult({
    required this.list,
    required this.allPage,
    required this.limit,
    required this.total,
    this.source = 'wy',
  });
}

class WyTag {
  final String id;
  final String name;
  const WyTag({required this.id, required this.name});
}

class WyTagGroup {
  final String name;
  final List<WyTag> list;
  const WyTagGroup({required this.name, required this.list});
}

class WyTags {
  final List<WyTagGroup> tags; // 分组标签
  final List<WyTag> hot; // 热门标签
  final String source;
  const WyTags({required this.tags, required this.hot, this.source = 'wy'});
}
