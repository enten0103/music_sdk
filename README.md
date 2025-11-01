## music_sdk

一个基于 Dart/Flutter 的音乐接口封装，其实现参考了LxMusic

当前实现：搜索、歌词、音质、热搜、联想、歌曲详情、歌单搜索与歌单曲目等。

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
// 通过静态工厂获取实现（也可自行注入自定义实现）
final MusicClient client = MusicClient.wy(); // 或 MusicClient.tx() / MusicClient.kg()

// 1) 搜索歌曲
final songs = await client.search('周杰伦', page: 1, limit: 20);
for (final s in songs.items) {
	print('${s.name} - ${s.artists.join('/')} (${s.duration.inSeconds}s)');
}

// 2) 获取歌词（包含翻译，如有）
final lyric = await client.getLyric(songs.items.first.id);
print(lyric.lyric);

// 3) 搜索歌单
final pls = await client.searchPlaylists('学习', page: 1, limit: 20);
print('歌单数: ${pls.items.length}');

// 4) 获取歌单曲目（返回通用歌曲简要模型）
final tracks = await client.getPlaylistTracks(pls.items.first.id, limit: 100);
print('tracks: ${tracks.length}');

// 5) 广场/标签（wy/tx 支持；kg 暂返回空集合）
final tags = await client.getTagsCommon();
final hotTag = tags.hot.isNotEmpty ? tags.hot.first : null;
if (hotTag != null) {
	final plaza = await client.listPlaylists(orderOrSort: 'hot', tag: hotTag.id, page: 1, limit: 30);
	print('最热歌单(按标签 ${hotTag.name}): ${plaza.items.length}');
}
```

### 流式获取歌单曲目

对于大歌单，建议使用流式接口

```dart
final playlistId = pls.items.first.id;
await for (final s in client.getPlaylistTracksStream(playlistId, limit: 200)) {
	print('stream item: ${s.name}');
}
```

说明：
- wy 源为真实流式：内部按批次（默认 batchSize=100）请求详情接口并逐条产出；
- 其它源（tx/kg）回退为一次性获取后逐条产出。

## 接口一览（MusicClient）

| 方法 | 返回类型 | 说明 |
| --- | --- | --- |
| search(String keyword, {int page = 1, int limit = 30}) | SearchResultCommon<SongBriefCommon> | 搜索歌曲，支持分页 |
| getLyric(String songIdOrMid) | LyricInfoCommon | 获取歌词（含原文与可选翻译） |
| searchPlaylists(String keyword, {int page = 1, int limit = 30}) | SearchResultCommon<PlaylistBriefCommon> | 搜索歌单，支持分页 |
| getPlaylistTracks(String playlistId, {int limit = 50}) | List<SongBriefCommon> | 获取歌单内曲目（通用歌曲简要信息） |
| getPlaylistTracksStream(String playlistId, {int limit = 50, int batchSize = 100}) | Stream<SongBriefCommon> | 流式获取歌单曲目；wy 为真实流式（分批请求详情），其它来源回退为一次性获取后逐条产出 |
| listPlaylists({String orderOrSort = 'hot', String? tag, int page = 1, int limit = 30}) | SearchResultCommon<PlaylistBriefCommon> | 最热/最新歌单列表（wy: order+tagName；tx: sortId+tagId；kg 暂返回空） |
| getTagsCommon() | TagsCommon | 获取通用标签（分组+热门）；wy/tx 支持，kg 暂为空 |

说明：接口仅定义通用能力；不同来源的具体实现可能具备更多扩展方法，但不在本 README 中介绍。

### 实例获取（工厂方法）

- MusicClient.wy() → 返回使用“网易云”实现的 MusicClient
- MusicClient.tx() → 返回使用“QQ 音乐”实现的 MusicClient
- MusicClient.kg() → 返回使用“酷狗音乐”实现的 MusicClient（当前支持搜索/歌词，歌单广场/标签暂空）

你也可以实现自定义的 MusicClient，并在应用中按需注入。

## 通用模型（核心）

### SongBriefCommon（歌曲简要信息）

| 字段 | 类型 | 必填 | 说明 | 示例 |
| --- | --- | --- | --- | --- |
| id | String | 是 | 统一为字符串，兼容不同来源的 ID/MID | "0039MnYb0qxYhV" 或 "183962"
| name | String | 是 | 歌名 | "稻香"
| artists | List<String> | 是 | 演唱者（多位用列表） | ["周杰伦"]
| album | String | 是 | 专辑名 | "魔杰座"
| picUrl | String | 是 | 封面图 URL | https://y.gtimg.cn/music/photo_new/T002R300x300M000abc.jpg
| duration | Duration | 是 | 时长 | Duration(seconds: 214)
| source | MusicSource | 是 | 来源标记（wy/tx/kg 等） | MusicSource.tx

### LyricInfoCommon（歌词信息）

| 字段 | 类型 | 必填 | 说明 | 示例 |
| --- | --- | --- | --- | --- |
| lyric | String | 是 | 原文歌词（可能为空字符串） | "[00:00.00] 作词：...\n[00:10.00] ..."
| tlyric | String? | 否 | 翻译歌词（可选） | "[00:10.00] 翻译句子..." 或 null

### PlaylistBriefCommon（歌单简要信息）

| 字段 | 类型 | 必填 | 说明 | 示例 |
| --- | --- | --- | --- | --- |
| id | String | 是 | 歌单标识（统一字符串） | "74839201" 或 "905b7e0c..."
| name | String | 是 | 歌单名 | "学习刷题 BGM"
| coverUrl | String | 是 | 封面图 URL | https://p.qpic.cn/music_cover/xxx.jpg
| creator | String? | 否 | 创建者 | "某用户"
| trackCount | int? | 否 | 曲目数 | 50
| playCount | int? | 否 | 播放量 | 1234567
| source | MusicSource | 是 | 来源标记（wy/tx/kg 等） | MusicSource.wy

### SearchResultCommon<T>（通用分页结果）

| 字段 | 类型 | 必填 | 说明 | 示例 |
| --- | --- | --- | --- | --- |
| items | List<T> | 是 | 结果列表 | [ ... ]
| total | int | 是 | 结果总数（可用于计算总页数） | 1234
| page | int | 是 | 当前页（从 1 开始） | 1
| limit | int | 是 | 每页条数 | 30
| source | MusicSource | 是 | 来源标记（wy/tx/kg 等） | MusicSource.tx

### 标签模型（通用）

#### TagCommon

| 字段 | 类型 | 必填 | 说明 | 示例 |
| --- | --- | --- | --- | --- |
| id | String | 是 | 标签标识（wy: 名称；tx: id） | "华语" / "tag_123" |
| name | String | 是 | 标签名称 | "华语" |

#### TagGroupCommon

| 字段 | 类型 | 必填 | 说明 | 示例 |
| --- | --- | --- | --- | --- |
| name | String | 是 | 分组名称 | "语种" |
| list | List<TagCommon> | 是 | 该分组下的标签列表 | [TagCommon(...)] |

#### TagsCommon

| 字段 | 类型 | 必填 | 说明 | 示例 |
| --- | --- | --- | --- | --- |
| groups | List<TagGroupCommon> | 是 | 分组标签 | [...] |
| hot | List<TagCommon> | 是 | 热门标签 | [...] |
| source | MusicSource | 是 | 来源标记（wy/tx/kg 等） | MusicSource.wy |

## 设计约定

- 统一标识：所有 ID 以字符串表示，避免数值与字符串混用导致的跨源兼容问题。
- 分页：所有搜索方法提供 page/limit 参数；total 用于计算总页数。
- 时长：统一用 Duration 表示，便于 UI 友好展示。
- 错误：网络或上游异常建议以 Exception 抛出，由上层 UI/调用方处理。

## 示例

example 目录包含控制台与 Flutter 示例，演示如何用“统一接口”驱动 UI 与交互（示例中可能注入某些实现，但本文不讨论具体实现）。

## 贡献与注意

- 本库以学习与集成测试为目的，请合理使用接口。
- 网络请求默认带有必要 Header 与加密参数，若接口策略调整，请关注后续更新。
- 欢迎提交 Issue/PR，补充与完善更多通用能力与适配层。
