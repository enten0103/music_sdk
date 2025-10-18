import 'dart:math';

/// 生成 QQ 常用的 guid（10~16 位数字字符串）。
/// 这里采用常见实现：以时间戳与随机数组合生成 10 位数字。
String txGenGuid() {
  final r = Random();
  final ts = DateTime.now().millisecondsSinceEpoch % 10000000000; // 10 位上限
  final salt = r.nextInt(100000);
  final v = (ts ^ salt) % 10000000000;
  return v.abs().toString().padLeft(10, '0');
}

/// 构造 musicu 请求体。
/// 大多数模块支持直接传 {"data": {\<modules>}} 的结构；
/// 某些模块（尤其是播放直链 vkey）可能需要 top-level 的 comm 字段或 sign 参数。
Map<String, dynamic> txBuildMusicuBody(
  Map<String, dynamic> modules, {
  String? uin,
  String? guid,
}) {
  // 默认采用 data 包裹模式，兼容常见的详情/搜索类模块
  return {'data': modules};
}

/// 计算 QQ musicu sign 的占位方法。
/// 注意：QQ 的 sign 算法经常调整，且与具体模块/参数相关，
/// 常见做法是计算 sha256 或 hmac 的变种，但具体拼接与密钥不可公开稳定依赖。
/// 这里返回 null，表示不附带 sign；如遇到接口需要 sign，可在此实现并在请求中附加。
// String? txComputeSign(String dataJson) {
//   // TODO: 若需要，可在此实现 sign 逻辑，并返回对应的 hex 字符串。
//   return null;
// }
