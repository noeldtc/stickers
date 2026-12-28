import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickers/generated/intl/app_localizations.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/pages/crop_page.dart';
import 'package:stickers/src/pages/edit_page.dart';
import 'package:stickers/src/widgets/draw_layer.dart';
import 'package:stickers/src/widgets/pegatina.dart';

void main() {
  testWidgets('al girar, el dibujo se reescala con el lienzo', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(412, 892);
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: EditPage(StickerPack("p", "a", "id", [], "1", false), 0, "/no/existe.png", MediaType.picture),
    ));
    await t.pumpAndSettle();
    t.takeException(); // la imagen no existe: da igual para el trazo
    await t.tap(find.text("Draw"));
    await t.pumpAndSettle();

    final lienzo = find.descendant(of: find.byType(MarcoTroquel), matching: find.byType(RepaintBoundary)).first;
    final antes = t.getSize(lienzo);
    await t.drag(lienzo, const Offset(60, 0));
    await t.pumpAndSettle();
    DrawingPainter pintor() => t.widget<DrawLayer>(find.byType(DrawLayer)).painter;
    expect(pintor().scaleFactor, closeTo(antes.width / 512, .001));

    t.view.physicalSize = const Size(892, 412);
    await t.pumpAndSettle();
    final despues = t.getSize(lienzo);
    expect(despues.width, isNot(closeTo(antes.width, 1)));
    expect(pintor().scaleFactor, closeTo(despues.width / 512, .001));
  });
}
