import 'dart:io';

import 'package:music_sdk/music_sdk.dart';

Future<void> main(List<String> args) async {
  // 通过第一个参数选择源：wy 或 tx，默认 wy
  final src =
      args.isNotEmpty && (args.first.toLowerCase() == 'tx') ? 'tx' : 'wy';
  final MusicClient client =
      src == 'tx' ? TxAdapter(TxClient()) : WyAdapter(WyClient());

  stdout.writeln('== example ($src) ==');

  // 1) 搜索
  final keyword = args.length > 1 ? args.sublist(1).join(' ') : '周杰伦';
  stdout.writeln('搜索: $keyword');
  try {
    final search = await client.search(keyword, page: 1, limit: 5);
    stdout.writeln('搜索结果：共 ${search.total} 首，展示前 ${search.items.length} 条');
    for (final s in search.items) {
      stdout.writeln(
          ' - ${s.name} / ${s.artists.join('/')} [${s.duration.inMinutes}:${(s.duration.inSeconds % 60).toString().padLeft(2, '0')}] (${s.id})');
    }

    if (search.items.isNotEmpty) {
      final first = search.items.first;
      // 2) 歌词
      stdout.writeln('\n获取歌词: ${first.name} (${first.id})');
      final lyric = await client.getLyric(first.id);
      stdout.writeln('【原文歌词】\n${lyric.lyric.isEmpty ? '(无)' : lyric.lyric}');
      if ((lyric.tlyric ?? '').isNotEmpty) {
        stdout.writeln('\n【翻译】\n${lyric.tlyric}');
      }

      // 3) 封面与详情页（示例仅输出封面）
      stdout.writeln('封面: ${first.picUrl}');
    }
  } catch (e) {
    stderr.writeln('搜索/歌词/音质/封面测试失败: $e');
  }

  // 5) 热搜
  try {
    stdout.writeln('\n获取热搜...');
    final hot = src == 'tx'
        ? await TxClient().hotSearch()
        : await WyClient().hotSearch();
    stdout.writeln('热搜词（前10条）：');
    for (final k in hot.take(10)) {
      stdout.writeln(' - $k');
    }
  } catch (e) {
    stderr.writeln('热搜测试失败: $e');
  }

  // 6) 联想
  try {
    stdout.writeln('\n联想: 晴天');
    final tips = src == 'tx'
        ? await TxClient().tipSearch('晴天')
        : await WyClient().tipSearch('晴天');
    for (final t in tips.take(10)) {
      stdout.writeln(' - $t');
    }
  } catch (e) {
    stderr.writeln('联想测试失败: $e');
  }

  // 7) 歌单搜索
  try {
    stdout.writeln('\n歌单搜索: $keyword');
    final pls = await client.searchPlaylists(keyword, page: 1, limit: 10);
    stdout.writeln('歌单结果：共 ${pls.total} 个，展示前 ${pls.items.length} 条');
    for (final p in pls.items.take(5)) {
      stdout.writeln(
          ' - ${p.name} (id: ${p.id}) | 曲目: ${p.trackCount ?? '-'} | 播放: ${p.playCount ?? '-'}');
    }
    if (pls.items.isNotEmpty) {
      final firstPl = pls.items.first;
      stdout.writeln('封面: ${firstPl.coverUrl}');
    }
  } catch (e) {
    stderr.writeln('歌单搜索测试失败: $e');
  }

  stdout.writeln('\n== done ==');
}
