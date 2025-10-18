// Dart port of NeteaseCloudMusicApi crypto utilities (subset: weapi, eapi)
// References: .agent/utils/musicSdk/wy/utils/crypto.js

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:convert/convert.dart' as convert_hex;
import 'package:crypto/crypto.dart' as dart_crypto;
import 'package:pointycastle/export.dart' as pc;
import 'package:basic_utils/basic_utils.dart';

class _Aes {
  static Uint8List encryptCbc(Uint8List data, Uint8List key, Uint8List iv) {
    final cipher = pc.PaddedBlockCipher('AES/CBC/PKCS7')
      ..init(
        true,
        pc.PaddedBlockCipherParameters(
          pc.ParametersWithIV(pc.KeyParameter(key), iv),
          null,
        ),
      );
    return cipher.process(data);
  }

  static Uint8List encryptEcb(Uint8List data, Uint8List key) {
    final cipher = pc.PaddedBlockCipher('AES/ECB/PKCS7')
      ..init(true, pc.PaddedBlockCipherParameters(pc.KeyParameter(key), null));
    return cipher.process(data);
  }
}

class WyCrypto {
  static final Uint8List _iv = Uint8List.fromList(
    utf8.encode('0102030405060708'),
  );
  static final Uint8List _presetKey = Uint8List.fromList(
    utf8.encode('0CoJUm6Qyw8W8jud'),
  );
  static final Uint8List _linuxKey = Uint8List.fromList(
    utf8.encode('rFgB&h#%2?^eDg:Q'),
  );
  static final Uint8List _eapiKey = Uint8List.fromList(
    utf8.encode('e82ckenh8dichen8'),
  );
  static const _base62 =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  static Map<String, String> weapi(Map<String, dynamic> object) {
    final text = jsonEncode(object);
    final rnd = Random.secure();
    final secretKey = List<int>.generate(
      16,
      (_) => _base62.codeUnitAt(rnd.nextInt(62)),
    );

    final first = _Aes.encryptCbc(
      Uint8List.fromList(utf8.encode(text)),
      _presetKey,
      _iv,
    );
    final firstB64 = base64Encode(first);
    final second = _Aes.encryptCbc(
      Uint8List.fromList(utf8.encode(firstB64)),
      Uint8List.fromList(secretKey),
      _iv,
    );
    final params = base64Encode(second);

    // RSA NO PADDING with public key from reference
    // In Dart, PointyCastle supports RSA/None/PKCS1; NO_PADDING is not available in stable.
    // For wy/weapi, client actually sends encSecKey computed the same as JS.
    // We'll mimic by reversing secretKey, left-pad to 128 bytes, and do RSA/None/NoPadding.
    final pubPem = '''-----BEGIN PUBLIC KEY-----
MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDgtQn2JZ34ZC28NWYpAUd98iZ37BUrX/aKzmFbt7clFSs6sXqHauqKWqdtLkF2KexO40H1YTX8z2lSgBBOAxLsvaklV8k4cBFK9snQXE9/DDaFt6Rr7iVZMldczhC0JNgTz+SHXT6CBHuX3e9SdB1Ua44oncaTWz7OBGLbCiK45wIDAQAB
-----END PUBLIC KEY-----''';
    final reversed = secretKey.reversed.toList();
    final padded = Uint8List(128)
      ..setRange(128 - reversed.length, 128, reversed);

    final pc.RSAPublicKey publicKey = CryptoUtils.rsaPublicKeyFromPem(pubPem);
    final engine = pc.RSAEngine()
      ..init(true, pc.PublicKeyParameter<pc.RSAPublicKey>(publicKey));
    final enc = engine.process(padded);
    final encSecKey = convert_hex.hex.encode(enc);

    return {'params': params, 'encSecKey': encSecKey};
  }

  static Map<String, String> linuxapi(Map<String, dynamic> object) {
    final text = jsonEncode(object);
    final eparams = _Aes.encryptEcb(
      Uint8List.fromList(utf8.encode(text)),
      _linuxKey,
    ).toList();
    return {'eparams': convert_hex.hex.encode(eparams).toUpperCase()};
  }

  static Map<String, String> eapi(String url, Object object) {
    final text = object is Map<String, dynamic>
        ? jsonEncode(object)
        : object.toString();
    final message = 'nobody${url}use${text}md5forencrypt';
    final digest = dart_crypto.md5.convert(utf8.encode(message)).toString();
    final data = '$url-36cd479b6b5-$text-36cd479b6b5-$digest';
    final params = _Aes.encryptEcb(
      Uint8List.fromList(utf8.encode(data)),
      _eapiKey,
    ).toList();
    return {'params': convert_hex.hex.encode(params).toUpperCase()};
  }
}
