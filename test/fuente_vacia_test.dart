import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:stickers/src/fonts_api/font_file.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('fuentes'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<ByteData> datos() async => ByteData.sublistView(Uint8List.fromList([1, 2, 3]));

  test('copia la fuente si no existe o quedó vacía', () async {
    final f = File('${dir.path}/a.ttf');
    await asegurarFuente(f, datos);
    expect(f.readAsBytesSync(), [1, 2, 3]);
    f.writeAsBytesSync([]);
    await asegurarFuente(f, datos);
    expect(f.readAsBytesSync(), [1, 2, 3]);
  });

  test('dos copias a la vez no dejan el fichero a medias ni temporales', () async {
    final f = File('${dir.path}/a.ttf');
    await Future.wait([asegurarFuente(f, datos), asegurarFuente(f, datos)]);
    expect(f.readAsBytesSync(), [1, 2, 3]);
    expect(dir.listSync(), hasLength(1));
  });
}
