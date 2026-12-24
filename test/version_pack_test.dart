import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/constants.dart';
import 'package:stickers/src/globals.dart';

void main() {
  late Directory dir;
  late StickerPack pack;

  setUp(() {
    dir = Directory.systemTemp.createTempSync("packs_test");
    packsDir = dir.path;
    pack = StickerPack("t", "a", "id1", [], "1", false);
    packs = [pack];
  });
  tearDown(() => dir.deleteSync(recursive: true));

  String versionEnDisco() => (jsonDecode(File("${dir.path}/packs.json").readAsStringSync()) as List).first["imageDataVersion"];

  test('onEdit guarda en disco la versión ya incrementada', () async {
    await pack.onEdit();
    expect(pack.imageDataVersion, "2");
    expect(versionEnDisco(), "2");
  });

  test('onEdit no revienta con una versión no numérica importada', () async {
    pack.imageDataVersion = "1.0";
    await pack.onEdit();
    expect(pack.imageDataVersion, "1");
    expect(versionEnDisco(), "1");
  });
}
