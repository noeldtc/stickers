import 'package:flutter/material.dart';
import 'package:stickers/generated/intl/app_localizations.dart';
import 'package:stickers/src/widgets/pegatina.dart';

/// El hueco de la rejilla para crear un pack.
class NewPackTile extends StatelessWidget {
  const NewPackTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final texto = AppLocalizations.of(context)!.createPack;
    return Semantics(
      button: true,
      label: texto,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            children: [
              const Expanded(
                child: Center(
                  child: FractionallySizedBox(
                    widthFactor: .7,
                    child: AspectRatio(aspectRatio: 1, child: DashedSlot(highlight: true)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(texto, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}
