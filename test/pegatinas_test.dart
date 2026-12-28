import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stickers/src/data/sticker.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/widgets/pack_pile.dart';
import 'package:stickers/src/widgets/sticker_sheet.dart';

StickerPack _pack(int n) => StickerPack(
      "brainrot",
      "yo",
      "p",
      List.generate(n, (i) => Sticker("/no/existe/$i.webp", ["😀"])),
      "1",
      false,
    );

Future<void> _montar(WidgetTester t, Widget w) =>
    t.pumpWidget(MaterialApp(home: Scaffold(body: w)));

void main() {
  testWidgets('el montón enseña título y número, y se pulsa', (t) async {
    var toques = 0, largos = 0;
    await _montar(
        t, SizedBox(width: 180, height: 220, child: PackPile(_pack(5), onTap: () => toques++, onLongPress: () => largos++)));
    expect(find.text("brainrot"), findsOneWidget);
    expect(find.text("5"), findsOneWidget);
    await t.tap(find.byType(PackPile));
    await t.longPress(find.byType(PackPile));
    expect((toques, largos), (1, 1));
  });

  testWidgets('la hoja tiene 30 huecos: stickers, uno para añadir y vacíos', (t) async {
    t.view.physicalSize = const Size(1200, 6000);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    int? tocado;
    var anadidos = 0;
    await _montar(t, StickerSheet(_pack(5), onSticker: (i) => tocado = i, onAdd: () => anadidos++));
    expect(find.byType(StickerCut), findsNWidgets(5));
    expect(find.byType(DashedSlot), findsNWidgets(25));
    await t.tap(find.bySemanticsLabel("Sticker 2 de 5. Toca para editar"));
    await t.tap(find.bySemanticsLabel("Añadir sticker, 5 de 30"));
    expect((tocado, anadidos), (1, 1));
  });

  testWidgets('con 30 no queda hueco para añadir', (t) async {
    t.view.physicalSize = const Size(1200, 6000);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await _montar(t, StickerSheet(_pack(30), onSticker: (_) {}, onAdd: () {}));
    expect(find.byType(StickerCut), findsNWidgets(30));
    expect(find.byType(DashedSlot), findsNothing);
  });
}
