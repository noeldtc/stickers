import 'package:flutter/material.dart';
import 'package:stickers/src/theme/pegatinas.dart';

/// Herramienta del editor con aspecto de etiqueta pegada; lima cuando está activa.
class ToolTag extends StatelessWidget {
  const ToolTag(
      {super.key, required this.icon, required this.label, required this.onTap, this.selected = false, this.angle = 0});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Material(
        color: selected ? lima : Colors.white,
        elevation: 3,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Semantics(
            button: true,
            selected: selected,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 20, color: tintaPegatina),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: tintaPegatina),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
