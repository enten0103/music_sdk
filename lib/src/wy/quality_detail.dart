import '../http.dart';
import '../utils.dart';
import 'models.dart';

Future<List<WyQuality>> wyGetQualityDetail(int id) async {
  final resp = await HttpHelper.fetch(
    Uri.parse('https://music.163.com/api/song/music/detail/get?songId=$id'),
    headers: {'Origin': 'https://music.163.com'},
  );
  if (resp.statusCode != 200) return [];
  final body = resp.body as Map<String, dynamic>;
  if (body['code'] != 200) return [];
  final data = (body['data'] as Map).cast<String, dynamic>();

  final types = <WyQuality>[];
  void addType(String key, String label) {
    final size = (data[key] is Map && (data[key]['size'] is num))
        ? (data[key]['size'] as num)
        : null;
    if (size != null) {
      final s = sizeFormat(size);
      types.add(WyQuality(type: label, size: s));
    }
  }

  if (data['l'] != null && (data['l']['size'] is num)) {
    addType('l', '128k');
  } else if (data['m'] != null && (data['m']['size'] is num)) {
    addType('m', '128k');
  }
  if (data['h'] != null) addType('h', '320k');
  if (data['sq'] != null) addType('sq', 'flac');
  if (data['hr'] != null) addType('hr', 'hires');
  if (data['jm'] != null) addType('jm', 'master');
  if (data['je'] != null) addType('je', 'atmos');

  return types;
}
