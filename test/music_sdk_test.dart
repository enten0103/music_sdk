import 'package:flutter_test/flutter_test.dart';
import 'package:music_sdk/music_sdk.dart';

void main() {
  test('wy client simple construction', () {
    final wy = WyClient();
    expect(wy, isA<WyClient>());
  });

  test('tx client simple construction', () {
    final tx = TxClient();
    expect(tx, isA<TxClient>());
  });
}
