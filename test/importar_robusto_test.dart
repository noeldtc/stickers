import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stickers/src/mejoras/importar_robusto.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync("importar_test"));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('versionSiguiente tolera versiones no numéricas', () {
    expect(versionSiguiente("1"), "2");
    expect(versionSiguiente("1000"), "1001");
    expect(versionSiguiente("1.0"), "1");
    expect(versionSiguiente(""), "1");
    expect(versionSiguiente("abc"), "1");
  });

  test('limpiarOrigenImportado no borra la carpeta que contiene el fichero', () async {
    final otro = File("${tmp.path}/otro.txt")..writeAsStringSync("x");
    final f = File("${tmp.path}/pack.zip")..writeAsStringSync("z");
    await limpiarOrigenImportado(f);
    expect(f.existsSync(), isFalse);
    expect(otro.existsSync(), isTrue);
    expect(tmp.existsSync(), isTrue);
  });

  test('limpiarOrigenImportado borra la subcarpeta propia de file_picker', () async {
    final sub = Directory("${tmp.path}/file_picker/123")..createSync(recursive: true);
    final f = File("${sub.path}/pack.zip")..writeAsStringSync("z");
    await limpiarOrigenImportado(f);
    expect(sub.existsSync(), isFalse);
    expect(Directory("${tmp.path}/file_picker").existsSync(), isTrue);
  });

  test('limpiarOrigenImportado no falla si el fichero no existe', () async {
    await limpiarOrigenImportado(File("${tmp.path}/nada.zip"));
  });

  test('ordenarPorNombre usa orden natural', () {
    final l = ["10.webp", "2.webp", "1.webp", "b.png"].map((n) => File("${tmp.path}/$n")).toList();
    expect(ordenarPorNombre(l).map((e) => e.uri.pathSegments.last), ["1.webp", "2.webp", "10.webp", "b.png"]);
  });

  test('parsearStickify aplica valores por defecto y salta ficheros inexistentes', () {
    File("${tmp.path}/a.webp").writeAsStringSync("a");
    final packs = parsearStickify({
      "sticker_packs": [
        {
          "name": "P",
          "publisher": "Yo",
          "identifier": "id1",
          "animated_sticker_pack": null,
          "stickers": [
            {"image_file": "a.webp", "emojis": []},
            {"image_file": "falta.webp", "emojis": ["😀"]},
            {"image_file": "a.webp"},
          ],
        },
        {"stickers": null},
      ]
    }, tmp.path);
    expect(packs.length, 2);
    expect(packs[0].animated, isFalse);
    expect(packs[0].imageDataVersion, "1");
    expect(packs[0].stickers.length, 2);
    expect(packs[0].stickers[0].emojis, ["❤"]);
    expect(packs[0].stickers[1].emojis, ["❤"]);
    expect(packs[1].stickers, isEmpty);
  });

  test('limpiarCacheMedios vacía carpetas no vacías y protege pack_* recientes', () async {
    File("${tmp.path}/a.tmp.png").writeAsStringSync("a");
    Directory("${tmp.path}/viejo/sub").createSync(recursive: true);
    File("${tmp.path}/viejo/sub/x").writeAsStringSync("x");
    Directory("${tmp.path}/pack_1/sub").createSync(recursive: true);
    await limpiarCacheMedios(tmp.path);
    expect(File("${tmp.path}/a.tmp.png").existsSync(), isFalse);
    expect(Directory("${tmp.path}/viejo").existsSync(), isFalse);
    expect(Directory("${tmp.path}/pack_1").existsSync(), isTrue);
    await limpiarCacheMedios(tmp.path, proteger: Duration.zero);
    expect(Directory("${tmp.path}/pack_1").existsSync(), isFalse);
  });
}
