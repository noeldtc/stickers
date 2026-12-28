import 'dart:math';

import 'package:flutter/material.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/util.dart';
import 'package:stickers/src/widgets/pegatina.dart';

export 'package:stickers/src/widgets/pegatina.dart' show StickerCut, DashedSlot;

/// La hoja de un pack: 30 huecos, los ocupados con su pegatina.
class StickerSheet extends StatelessWidget {
  const StickerSheet(this.pack, {super.key, required this.onSticker, required this.onAdd});

  final StickerPack pack;
  final ValueChanged<int> onSticker;
  final VoidCallback onAdd;

  static const maximo = 30;

  @override
  Widget build(BuildContext context) {
    final total = pack.stickers.length;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: max(total, maximo),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: colCount(MediaQuery.sizeOf(context).width),
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemBuilder: (context, index) {
        if (index < total) {
          return Semantics(
            button: true,
            label: etiquetaSticker(index, total),
            excludeSemantics: true,
            onTap: () => onSticker(index),
            child: GestureDetector(
              onTap: () => onSticker(index),
              child: StickerCut(pack.stickers[index].source, angle: giro(index) / 1.6),
            ),
          );
        }
        if (index == total) {
          return Semantics(
            button: true,
            label: etiquetaAnadirSticker(total),
            excludeSemantics: true,
            onTap: onAdd,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAdd,
              child: const DashedSlot(highlight: true),
            ),
          );
        }
        return const ExcludeSemantics(child: DashedSlot());
      },
    );
  }
}

/// Etiqueta de accesibilidad de un sticker (posición base 0 → "Sticker 1 de N").
String etiquetaSticker(int index, int total) => "Sticker ${index + 1} de $total. Toca para editar";

/// Etiqueta del botón de añadir sticker según cuántos hay ya (máximo 30).
String etiquetaAnadirSticker(int total) =>
    total >= 30 ? "Añadir sticker, no disponible: el pack ya tiene 30" : "Añadir sticker, $total de 30";
