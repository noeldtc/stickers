import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:stickers/src/data/load_store.dart';
import 'package:stickers/src/constants.dart';

void main() {
  test('saveTemp respeta la extensión', () async {
    final dir = Directory.systemTemp.createTempSync("tmp_rec");
    mediaCacheDir = dir.path;
    final a = await saveTemp(Uint8List.fromList([1, 2]));
    final b = await saveTemp(Uint8List.fromList([1, 2]), extension: "png");
    expect(a.path.endsWith(".tmp.webp"), isTrue);
    expect(b.path.endsWith(".tmp.png"), isTrue);
    dir.deleteSync(recursive: true);
  });
}
