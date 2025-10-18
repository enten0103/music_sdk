import 'dart:io';

import 'package:music_sdk/music_sdk.dart';

Future<void> main(List<String> args) async {
  final wy = WyClient();

  stdout.writeln('== wy example ==');

  // 1) 搜索
  final keyword = args.isNotEmpty ? args.join(' ') : '周杰伦';
  stdout.writeln('搜索: $keyword');
  try {
    final search = await wy.search(keyword, page: 1, limit: 5);
    stdout.writeln('搜索结果：共 ${search.total} 首，展示前 ${search.list.length} 条');
    for (final s in search.list) {
      stdout
          .writeln(' - ${s.name} / ${s.singer} [${s.interval}] (${s.songmid})');
    }

    if (search.list.isNotEmpty) {
      final first = search.list.first;
      // 2) 歌词
      stdout.writeln('\n获取歌词: ${first.name} (${first.songmid})');
      final lyric = await wy.getLyric(first.songmid);
      stdout.writeln('【原文歌词】\n${lyric.lyric.isEmpty ? '(无)' : lyric.lyric}');
      if (lyric.tlyric.isNotEmpty) {
        stdout.writeln('\n【翻译】\n${lyric.tlyric}');
      }
      if (lyric.rlyric.isNotEmpty) {
        stdout.writeln('\n【罗马音】\n${lyric.rlyric}');
      }

      // 3) 质量信息
      stdout.writeln('\n获取音质信息: ${first.songmid}');
      final quality = await wy.getQualityDetail(first.songmid);
      stdout.writeln(
          '可用音质: ${quality.types.map((e) => '${e.type}(${e.size})').join(', ')}');

      // 4) 封面与详情页
      final pic = await wy.getPic(first.songmid);
      final link = wy.getMusicDetailPageUrl(first.songmid);
      stdout.writeln('封面: $pic');
      stdout.writeln('详情页: $link');
    }
  } catch (e) {
    stderr.writeln('搜索/歌词/音质/封面测试失败: $e');
  }

  // 5) 热搜
  try {
    stdout.writeln('\n获取热搜...');
    final hot = await wy.hotSearch();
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
    final tips = await wy.tipSearch('晴天');
    for (final t in tips.take(10)) {
      stdout.writeln(' - $t');
    }
  } catch (e) {
    stderr.writeln('联想测试失败: $e');
  }

  // 7) 歌单搜索
  try {
    stdout.writeln('\n歌单搜索: $keyword');
    final pls = await wy.searchPlaylists(keyword, page: 1, limit: 10);
    stdout.writeln('歌单结果：共 ${pls.total} 个，展示前 ${pls.list.length} 条');
    for (final p in pls.list.take(5)) {
      stdout.writeln(
          ' - ${p.name} (id: ${p.id}) | 曲目: ${p.trackCount} | 播放: ${p.playCount}');
    }
    if (pls.list.isNotEmpty) {
      final firstPl = pls.list.first;
      stdout.writeln('封面: ${firstPl.coverImgUrl}');
      stdout.writeln('详情页: https://music.163.com/#/playlist?id=${firstPl.id}');
    }
  } catch (e) {
    stderr.writeln('歌单搜索测试失败: $e');
  }

  stdout.writeln('\n== done ==');
}
