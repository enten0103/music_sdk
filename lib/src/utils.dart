String formatPlayTime(num seconds) {
  final total = seconds.floor();
  final m = (total ~/ 60).toString().padLeft(2, '0');
  final s = (total % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

String sizeFormat(num bytes) {
  if (bytes <= 0) return '0B';
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var size = bytes.toDouble();
  var unit = 0;
  while (size >= 1024 && unit < units.length - 1) {
    size /= 1024;
    unit++;
  }
  return '${size.toStringAsFixed(size >= 100
      ? 0
      : size >= 10
      ? 1
      : 2)}${units[unit]}';
}

String formatSingerName(
  List<dynamic>? singers, {
  String nameKey = 'name',
  String join = '、',
}) {
  if (singers == null) return '';
  final names = <String>[];
  for (final s in singers) {
    final name = (s is Map) ? (s[nameKey]?.toString() ?? '') : s.toString();
    if (name.isNotEmpty) names.add(name);
  }
  return names.join(join);
}
