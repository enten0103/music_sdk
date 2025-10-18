import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:pointycastle/export.dart';

/// 解密 QQ 的 QRC 歌词（十六进制字符串 -> 明文UTF-8）。
/// 算法：TripleDES(EDE) ECB，无填充；随后 zlib 解压。
String txQrcDecrypt(String hex) {
  if (hex.isEmpty) return '';
  final clean = hex.replaceAll(RegExp(r'\s+'), '');
  final data = Uint8List.fromList(_hexToBytes(clean));
  // 3DES key，来自 JS 实现
  final keyBytes = Uint8List.fromList(utf8.encode('!@#)(*\$%123ZXC!@!@#)(NHL'));
  final engine = DESedeEngine();
  engine.init(false, KeyParameter(keyBytes)); // false = decrypt

  final out = BytesBuilder();
  final block = Uint8List(8);
  for (int i = 0; i + 8 <= data.length; i += 8) {
    final inp = data.sublist(i, i + 8);
    final processed = engine.processBlock(inp, 0, block, 0);
    out.add(block.sublist(0, processed));
  }

  final decrypted = out.toBytes();
  // zlib 解压
  final decompressed = ZLibCodec().decode(decrypted);
  return utf8.decode(decompressed, allowMalformed: true);
}

List<int> _hexToBytes(String hex) {
  final result = <int>[];
  for (int i = 0; i < hex.length; i += 2) {
    final byteStr = hex.substring(i, i + 2);
    result.add(int.parse(byteStr, radix: 16));
  }
  return result;
}
