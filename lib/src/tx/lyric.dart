import '../http.dart';
import 'models.dart';
import 'dart:convert';
import 'utils/qrc.dart';

bool _isLikelyEncryptedHex(String s) {
  // 粗略判断：只包含十六进制大写字符与换行，且长度较长
  final cleaned = s.replaceAll(RegExp(r'\s+'), '');
  if (cleaned.length < 64) return false;
  return RegExp(r'^[0-9A-Fa-f]+$').hasMatch(cleaned);
}

Future<int?> _resolveSongIdByMid(String songMid) async {
  final uri = Uri.parse('https://u.y.qq.com/cgi-bin/musicu.fcg');
  final body = {
    'comm': {'ct': '19', 'cv': '1859', 'uin': '0'},
    'req': {
      'module': 'music.pf_song_detail_svr',
      'method': 'get_song_detail_yqq',
      'param': {'song_type': 0, 'song_mid': songMid},
    },
  };
  final resp = await HttpHelper.fetch(
    uri,
    method: 'POST',
    headers: const {
      'Content-Type': 'application/json',
      'User-Agent':
          'Mozilla/5.0 (compatible; MSIE 9.0; Windows NT 6.1; WOW64; Trident/5.0)',
    },
    body: jsonEncode(body),
  );
  final data = resp.body as Map<String, dynamic>;
  if ((data['code'] ?? -1) != 0 || (data['req'] as Map?)?['code'] != 0) {
    return null;
  }
  final track = ((data['req'] as Map)['data'] as Map)['track_info'] as Map?;
  final idVal = track?['id'];
  if (idVal is int) return idVal;
  if (idVal is num) return idVal.toInt();
  return null;
}

String _tryDecodeBase64(String s) {
  final raw = s.trim();
  if (raw.isEmpty) return s;
  // 去除换行与空格，仅用于判断与解码
  final cleaned = raw.replaceAll(RegExp(r'\s+'), '');
  // base64 合法性粗略判断：长度为4的倍数，且只包含 base64 字符
  final isB64 =
      cleaned.length % 4 == 0 && RegExp(r'^[A-Za-z0-9+/=]+$').hasMatch(cleaned);
  if (!isB64) return s;
  try {
    final decoded = utf8.decode(base64.decode(cleaned), allowMalformed: true);
    // 简单启发：常见歌词包含方括号时间标签或可读字符
    if (decoded.contains('[') || decoded.contains(']')) return decoded;
    return decoded; // 即便没有方括号，也可能是纯文本
  } catch (_) {
    return s;
  }
}

Future<TxLyricInfo> txGetLyric(String songMid) async {
  // 对齐 JS：music.musichallSong.PlayLyricInfo.GetPlayLyricInfo
  final uri = Uri.parse('https://u.y.qq.com/cgi-bin/musicu.fcg');
  final songId = await _resolveSongIdByMid(songMid);
  final param = {
    'format': 'json',
    // 请求明文，避免返回 qrc 加密内容
    'crypt': 0,
    'ct': 19,
    'cv': 1873,
    'interval': 0,
    'lrc_t': 0,
    'qrc': 0,
    'qrc_t': 0,
    'roma': 0,
    'roma_t': 0,
    'trans': 1,
    'trans_t': 0,
    'type': -1,
  };
  if (songId != null) {
    param['songID'] = songId;
  } else {
    param['songMid'] = songMid;
  }
  final body = {
    'comm': {'ct': '19', 'cv': '1859', 'uin': '0'},
    'req': {
      'method': 'GetPlayLyricInfo',
      'module': 'music.musichallSong.PlayLyricInfo',
      'param': param,
    },
  };
  final resp = await HttpHelper.fetch(
    uri,
    method: 'POST',
    headers: const {
      'Content-Type': 'application/json',
      'Referer': 'https://y.qq.com',
    },
    body: jsonEncode(body),
  );
  final data = resp.body as Map<String, dynamic>;
  if ((data['code'] ?? -1) != 0 || (data['req'] as Map?)?['code'] != 0) {
    throw Exception('tx lyric fetch failed');
  }
  final req = (data['req'] as Map)['data'] as Map<String, dynamic>;
  var lyric = (req['lyric'] ?? '') as String;
  var trans = (req['trans'] ?? '') as String;
  var qrc = (req['roma'] ?? '') as String; // 有些返回字段命名为 roma/qrc

  // 先尝试 Base64 解码（不少返回就是 base64 的 LRC 文本）
  lyric = _tryDecodeBase64(lyric);
  trans = _tryDecodeBase64(trans);
  qrc = _tryDecodeBase64(qrc);

  // 若检测到疑似加密十六进制内容，回退到旧接口获取明文
  if (_isLikelyEncryptedHex(lyric)) {
    final fallbackUri =
        Uri.parse(
          'https://c.y.qq.com/lyric/fcgi-bin/fcg_query_lyric_new.fcg',
        ).replace(
          queryParameters: {
            'songmid': songMid,
            'format': 'json',
            'nobase64': '1',
            'platform': 'yqq.json',
          },
        );
    final fb = await HttpHelper.fetch(
      fallbackUri,
      headers: const {'Referer': 'https://y.qq.com/portal/player.html'},
    );
    final fbData = fb.body as Map<String, dynamic>;
    lyric = (fbData['lyric'] ?? '') as String;
    trans = (fbData['trans'] ?? fbData['translatelrc'] ?? '') as String;
  }

  // 若 PlayLyricInfo 携带了 qrc，则尝试解密并将逐词信息整合回行级歌词
  if (qrc.isNotEmpty && _isLikelyEncryptedHex(qrc)) {
    try {
      final qrcText = txQrcDecrypt(qrc);
      // 简易整合：若行级歌词 lyric 已有时间标签，则保留其时间标签；
      // 否则直接使用解密得到的逐词内容（去除逐词时间分片，仅保留文本），可后续扩展更严格的对齐。
      if (lyric.trim().isEmpty) {
        // 移除 (start,duration,0) 片段，仅保留词
        final lines = qrcText
            .split('\n')
            .map((line) => line.replaceAll(RegExp(r'\(\d+,\d+,\d+\)'), ''))
            .toList();
        lyric = lines.join('\n');
      }
    } catch (_) {
      // 解密失败忽略，不影响基础歌词返回
    }
  }

  return TxLyricInfo(lyric: lyric, tlyric: trans.isEmpty ? null : trans);
}
