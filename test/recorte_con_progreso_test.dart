import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:stickers/src/mejoras/ejecutor_unico.dart';

void main() {
  test('ignora la segunda llamada mientras hay una en marcha', () async {
    final e = EjecutorUnico();
    final c = Completer<void>();
    var n = 0;
    final a = e.ejecutar(() async {
      n++;
      await c.future;
    });
    expect(e.ocupado, isTrue);
    expect(await e.ejecutar(() async => n++), isFalse);
    c.complete();
    expect(await a, isTrue);
    expect(n, 1);
    expect(await e.ejecutar(() async => n++), isTrue);
    expect(n, 2);
  });

  test('libera el estado si la tarea falla', () async {
    final e = EjecutorUnico();
    await expectLater(e.ejecutar(() async => throw Exception('x')), throwsException);
    expect(e.ocupado, isFalse);
  });

}
