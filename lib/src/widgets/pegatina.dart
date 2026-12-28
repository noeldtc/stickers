import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:stickers/src/theme/pegatinas.dart';

/// Giro decorativo estable por posición (radianes). Solo se ve en la app.
double giro(int i) => const [-0.07, 0.05, -0.03, 0.07, -0.05][i % 5];

/// Un sticker con borde blanco de troquel. No modifica el fichero.
class StickerCut extends StatelessWidget {
  const StickerCut(this.path, {super.key, this.angle = 0, this.border = 5});

  final String path;
  final double angle;
  final double border;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: MarcoTroquel(
        border: border,
        child: Image.file(
          File(path),
          fit: BoxFit.contain,
          cacheWidth: 320,
          errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: tintaPegatina)),
        ),
      ),
    );
  }
}

/// El borde blanco con sombra de una pegatina.
class MarcoTroquel extends StatelessWidget {
  const MarcoTroquel({super.key, required this.child, this.border = 5});

  final Widget child;
  final double border;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final radio = c.biggest.shortestSide.isFinite ? c.biggest.shortestSide * .22 : 24.0;
      return Container(
        padding: EdgeInsets.all(border),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radio),
          boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 6))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular((radio - border).clamp(0, radio)),
          child: ColoredBox(color: const Color(0xFFE9ECF1), child: child),
        ),
      );
    });
  }
}

/// Hueco discontinuo; resaltado (lima y «+») cuando es donde se añade.
class DashedSlot extends StatelessWidget {
  const DashedSlot({super.key, this.highlight = false});

  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = highlight ? scheme.primary : scheme.onSurface.withAlpha(40);
    return CustomPaint(
      painter: _Discontinuo(color, highlight ? 3 : 2),
      child: highlight ? Center(child: Icon(Icons.add, size: 36, color: color)) : const SizedBox.expand(),
    );
  }
}

class _Discontinuo extends CustomPainter {
  _Discontinuo(this.color, this.grosor);

  final Color color;
  final double grosor;

  @override
  void paint(Canvas canvas, Size size) {
    final borde = Path()
      ..addRRect(RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(grosor / 2), Radius.circular(size.shortestSide * .22)));
    final pincel = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor;
    for (final PathMetric m in borde.computeMetrics()) {
      for (double d = 0; d < m.length; d += 14) {
        canvas.drawPath(m.extractPath(d, d + 8), pincel);
      }
    }
  }

  @override
  bool shouldRepaint(_Discontinuo old) => old.color != color || old.grosor != grosor;
}

/// Etiqueta blanca pegada, con un contador de color.
class Etiqueta extends StatelessWidget {
  const Etiqueta(this.texto, {super.key, this.contador, this.angle = -0.05, this.colorContador = violetaContador});

  final String texto;
  final String? contador;
  final double angle;
  final Color colorContador;

  @override
  Widget build(BuildContext context) {
    const estilo = TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: tintaPegatina);
    return Transform.rotate(
      angle: angle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 8, offset: Offset(0, 3))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(texto, style: estilo, maxLines: 1, overflow: TextOverflow.ellipsis)),
            if (contador != null) ...[
              const SizedBox(width: 6),
              Text(contador!, style: estilo.copyWith(color: colorContador)),
            ],
          ],
        ),
      ),
    );
  }
}

/// La mesa punteada sobre la que se pegan los stickers.
class MesaPunteada extends StatelessWidget {
  const MesaPunteada({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _Puntos(Theme.of(context).colorScheme.onSurface.withAlpha(28)),
      child: child,
    );
  }
}

class _Puntos extends CustomPainter {
  _Puntos(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final puntos = <Offset>[
      for (double y = 11; y < size.height; y += 22)
        for (double x = 11; x < size.width; x += 22) Offset(x, y),
    ];
    canvas.drawPoints(
        PointMode.points,
        puntos,
        Paint()
          ..color = color
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_Puntos old) => old.color != color;
}
