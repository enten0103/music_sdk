## music_sdk

一个基于 Dart/Flutter 的网易云音乐（wy）接口封装，参考 .agent 下的 TS/JS 实现，复刻 weapi/eapi 加密逻辑并提供常用 API。

当前聚焦 wy 包：搜索、歌词、音质、热搜、联想、歌曲详情、歌单搜索与歌单曲目等。

示例工程：
- 控制台示例：`example/wy_example`
- Flutter UI 示例：`example/wy_flutter_example`

## 安装

本地开发通过 path 依赖引用；发布到 pub.dev 后可改为版本号依赖。

```yaml
dependencies:
	music_sdk:
		path: ../  # 按你的目录结构调整
```

导入：

```dart
import 'package:music_sdk/music_sdk.dart';
```

## 快速上手

```dart
final wy = WyClient();

// 1) 搜索歌曲
final songRes = await wy.search('周杰伦', page: 1, limit: 20);
for (final s in songRes.list) {
	print('${s.name} - ${s.singer} (${s.interval})');
}

// 2) 获取歌词（包含翻译/罗马音，如有）
final lyric = await wy.getLyric(songRes.list.first.songmid);
print(lyric.lyric);

// 3) 获取音质信息
final q = await wy.getQualityDetail(songRes.list.first.songmid);
print(q.types.map((e) => '${e.type}(${e.size})').join(', '));

// 4) 热搜 & 联想
final hot = await wy.hotSearch();
final tips = await wy.tipSearch('周');

// 5) 歌曲详情、封面、网页链接
final info = await wy.getMusicInfo(songRes.list.first.songmid);
final pic = await wy.getPic(songRes.list.first.songmid);
final url = wy.getMusicDetailPageUrl(songRes.list.first.songmid);

// 6) 批量拉取歌曲详情
final details = await wy.getMusicDetails([123, 456, 789]);

// 7) 搜索歌单
final plRes = await wy.searchPlaylists('华语流行', page: 1, limit: 20);
for (final p in plRes.list) {
	print('${p.name} · 曲目:${p.trackCount} · 播放:${p.playCount}');
}

// 8) 获取歌单曲目（返回 WySongBrief 列表）
final tracks = await wy.getPlaylistTracks(plRes.list.first.id, limit: 100);
print('tracks: ${tracks.length}');

// 9) 最热/最新歌单列表
final hotPl = await wy.listPlaylists(order: 'hot', tag: '全部', page: 1, limit: 30);
final newPl = await wy.listPlaylists(order: 'new', tag: '华语', page: 1, limit: 30);
print('hot: ${hotPl.list.length}, new: ${newPl.list.length}');

// 10) 获取歌单标签（分组 + 热门），结合最/新热歌单列表使用
final tags = await wy.getTags();
for (final g in tags.tags) {
	print('分组: ${g.name} => 标签数: ${g.list.length}');
}
for (final t in tags.hot) {
	print('热门: ${t.name}');
}
final tagName = tags.tags.isNotEmpty && tags.tags.first.list.isNotEmpty
		? tags.tags.first.list.first.name
		: '全部';
final byTag = await wy.listPlaylists(order: 'hot', tag: tagName, page: 1, limit: 30);
print('按标签($tagName) 最热歌单数量: ${byTag.list.length}');
```

## API 一览

- WyClient.search(String keyword, {int page = 1, int limit = 30}) → WySearchResult
	- 搜索歌曲，结果内含 `list: List<WySongBrief>`, `total`, `allPage`, `limit`
- WyClient.searchPlaylists(String keyword, {int page = 1, int limit = 30}) → WyPlaylistSearchResult
	- 搜索歌单，结果内含 `list: List<WyPlaylistBrief>` 及分页信息
- WyClient.getLyric(int songId) → WyLyricInfo
	- 获取歌词，含 `lyric`/`tlyric`/`rlyric`（如有），暂未解析逐字歌词 `crlyric`
- WyClient.getQualityDetail(int songId) → WyQualityInfo
	- 返回可用音质类型与大小：`128k`/`320k`/`flac`/`hires`/`master`/`atmos`（按可用性）
- WyClient.getMusicInfo(int songId) → Map
	- 原始歌曲详情 JSON（weapi/v3/song/detail）
- WyClient.getPic(int songId) → String
	- 专辑封面 URL
- WyClient.getMusicDetailPageUrl(int songId) → String
	- 网页端歌曲详情页链接
- WyClient.getMusicDetails(List<int> ids) → List<WySongBrief>
	- 批量获取歌曲简要信息（含音质）
- WyClient.getPlaylistTracks(int playlistId, {int limit = 50}) → List<WySongBrief>
	- 获取歌单内曲目简要信息（含音质），可通过 limit 控制最大返回条数
- WyClient.listPlaylists({String order = 'hot', String tag = '全部', int page = 1, int limit = 30}) → WyPlaylistSearchResult
	- 获取“最热/最新”歌单列表，可按分类(tag)与分页参数查询
- WyClient.getTagGroups() → List<WyTagGroup>
	- 获取带分组的歌单标签列表（等价于 JS 的 catalogue 接口）
- WyClient.getHotTags() → List<WyTag>
	- 获取热门歌单标签
- WyClient.getTags() → WyTags
	- 同时返回分组标签与热门标签
- WyClient.hotSearch() → List<String>
	- 热门搜索词
- WyClient.tipSearch(String keyword) → List<String>
	- 搜索联想提示

## 模型说明（节选）

- WySongBrief：`name`, `singer`, `albumName`, `interval`, `songmid`, `img`, `types(List<WyQuality>)`, `qualityMap`
- WyQuality：`type`（如 `320k`、`flac`）、`size`
- WyLyricInfo：`lyric`, `tlyric`, `rlyric`, `crlyric`
- WySearchResult：`list(List<WySongBrief>)`, `total`, `allPage`, `limit`
- WyPlaylistBrief：`id`, `name`, `coverImgUrl`, `trackCount`, `playCount`, `creatorName`, `description`
- WyPlaylistSearchResult：`list(List<WyPlaylistBrief>)`, `total`, `allPage`, `limit`, `source`
- WyQualityInfo：`types(List<WyQuality>)`
- WyTag：`id`, `name`
- WyTagGroup：`name`, `list(List<WyTag>)`
- WyTags：`tags(List<WyTagGroup>)`, `hot(List<WyTag>)`, `source`

## 示例

- 控制台：`example/wy_example` 展示搜索、歌词、音质、歌单搜索等用法。
- Flutter：`example/wy_flutter_example` 提供简单 UI，包含“歌曲/歌单”两个 Tab，
	- 歌曲详情页显示歌词与音质；
	- 歌单页支持“最热/最新”筛选，并联动标签下拉（分组/热门），也支持手动输入分类；
	- 歌单详情页展示曲目列表并可跳转歌曲详情。

## 注意事项

- 该库以学习与集成测试为目的，请合理使用接口。
- 网络请求默认带有必要 Header 与加密参数，若接口策略调整，请关注后续更新。
- 若你需要更多 wy 能力（排行榜、评论等），欢迎提 Issue 或 PR。
