import 'package:flutter/material.dart';
import 'package:stickers/generated/intl/app_localizations.dart';
import 'package:stickers/src/constants.dart';
import 'package:stickers/src/data/load_store.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/dialogs/delete_confirm_dialog.dart';
import 'package:stickers/src/dialogs/edit_pack_dialog.dart';
import 'package:stickers/src/globals.dart';
import 'package:stickers/src/mejoras/deshacer_borrado_pack.dart';
import 'package:stickers/src/telemetry/telemetry.dart';

Future<void> editarPack(BuildContext context, StickerPack pack) {
  Telemetry.tap('card.edit');
  return showDialog(context: context, builder: (_) => EditPackDialog(pack));
}

Future<void> duplicarPackConAviso(ScaffoldMessengerState messenger, StickerPack pack, VoidCallback refrescar) async {
  Telemetry.tap('card.duplicate');
  try {
    final copia = await Telemetry.measure('duplicate_pack', () => duplicarPack(pack, packsDir));
    packs.add(copia);
    savePacks(packs);
    refrescar();
    messenger.showSnackBar(SnackBar(content: Text("Creada «${copia.title}»")));
  } catch (e, st) {
    Telemetry.error('DuplicatePack', 'No se pudo duplicar', e, st);
    messenger.showSnackBar(const SnackBar(content: Text("No se pudo duplicar el pack")));
  }
}

/// Pide confirmación y borra con «deshacer». [alConfirmar] corre antes de borrar (p. ej. salir del pack).
Future<void> borrarPackConConfirmacion(BuildContext context, StickerPack pack, VoidCallback refrescar,
    {VoidCallback? alConfirmar}) async {
  Telemetry.tap('card.delete');
  final si = await showDialog<bool>(context: context, builder: (_) => DeleteConfirmDialog(pack.title));
  if (si != true || !context.mounted) return;
  Telemetry.event('pack_deleted', {'stickers': pack.stickers.length});
  final messenger = ScaffoldMessenger.of(context);
  alConfirmar?.call();
  borrarPackConDeshacer(
    messenger: messenger,
    lista: packs,
    pack: pack,
    directorio: "$packsDir/${pack.id}",
    guardar: () => savePacks(packs),
    refrescar: refrescar,
  );
}

/// Acciones de un pack al mantener pulsado su montón.
Future<void> menuDePack(BuildContext context, StickerPack pack, VoidCallback refrescar) async {
  final l = AppLocalizations.of(context)!;
  final accion = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (id, icono, texto) in [
            ('duplicar', Icons.copy, l.duplicate),
            ('editar', Icons.edit, l.edit),
            ('borrar', Icons.delete, l.delete),
          ])
            ListTile(leading: Icon(icono), title: Text(texto), onTap: () => Navigator.of(context).pop(id)),
        ],
      ),
    ),
  );
  if (accion == null || !context.mounted) return;
  switch (accion) {
    case 'duplicar':
      await duplicarPackConAviso(ScaffoldMessenger.of(context), pack, refrescar);
    case 'editar':
      await editarPack(context, pack);
      refrescar();
    case 'borrar':
      await borrarPackConConfirmacion(context, pack, refrescar);
  }
}
