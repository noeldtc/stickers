import 'package:flutter/material.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/theme/pegatinas.dart';
import 'package:stickers/src/widgets/pegatina.dart';

/// Un pack como un montón de pegatinas con su etiqueta.
class PackPile extends StatelessWidget {
  const PackPile(this.pack, {super.key, required this.onTap, this.onLongPress, this.index = 0});

  final StickerPack pack;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final int index;

  @override
  Widget build(BuildContext context) {
    final total = pack.stickers.length;
    final delante = total == 0 ? null : (pack.trayIcon ?? pack.stickers.first.source);
    final detras = total < 2 ? null : pack.stickers[1].source;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: "${pack.title}. ${resumenStickers(total)}",
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: onLongPress,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: LayoutBuilder(builder: (context, c) {
                      final lado = c.maxWidth * .82;
                      Widget capa(Widget w, Alignment a) =>
                          Align(alignment: a, child: SizedBox.square(dimension: lado, child: w));
                      return Stack(children: [
                        if (detras != null) capa(StickerCut(detras, angle: -.15 + giro(index)), Alignment.topLeft),
                        capa(
                          delante == null ? const DashedSlot() : StickerCut(delante, angle: giro(index + 1)),
                          Alignment.bottomRight,
                        ),
                      ]);
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Etiqueta(
                pack.title,
                contador: "$total",
                angle: giro(index) / 1.5,
                // WhatsApp pide al menos 3: el contador avisa en ámbar.
                colorContador: total < 3 ? ambarContador : violetaContador,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rejilla de montones: dos columnas en un teléfono, más en pantallas anchas.
SliverGridDelegate rejillaDeMontones(BuildContext context) {
  final ancho = MediaQuery.sizeOf(context).width;
  final columnas = (ancho / 200).floor().clamp(2, 6);
  final lado = (ancho - 32) / columnas;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: columnas,
    mainAxisSpacing: 8,
    mainAxisExtent: lado + MediaQuery.textScalerOf(context).scale(34),
  );
}

/// Resumen del número de stickers de un pack (WhatsApp exige entre 3 y 30).
String resumenStickers(int total) {
  if (total == 0) return "Sin stickers · faltan 3 para WhatsApp";
  final s = total == 1 ? "1 sticker" : "$total stickers";
  if (total < 3) return "$s · faltan ${3 - total} para WhatsApp";
  if (total >= 30) return "$s · pack completo";
  return "$s de 30";
}
