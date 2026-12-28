import 'package:stickers/src/telemetry/telemetry.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stickers/generated/intl/app_localizations.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/dialogs/edit_sticker_dialog.dart';
import 'package:stickers/src/dialogs/error_dialog.dart';
import 'package:stickers/src/globals.dart';
import 'package:stickers/src/media_router.dart';
import 'package:stickers/src/mejoras/anadir_varios_stickers.dart';
import 'package:stickers/src/mejoras/exportar_pack_robusto.dart';
import 'package:stickers/src/util.dart';
import 'package:stickers/src/widgets/pack_actions.dart';
import 'package:stickers/src/widgets/pack_pile.dart';
import 'package:stickers/src/widgets/pegatina.dart';
import 'package:stickers/src/widgets/sticker_sheet.dart';

export 'package:stickers/src/widgets/sticker_sheet.dart' show etiquetaSticker, etiquetaAnadirSticker;

class StickerPackPage extends StatefulWidget {
  final StickerPack pack;
  final Function deleteCallback;

  const StickerPackPage(this.pack, this.deleteCallback, {super.key});

  static const routeName = "/pack";

  @override
  State<StickerPackPage> createState() => StickerPackPageState();
}

class StickerPackPageState extends State<StickerPackPage> {
  void _refrescar() {
    if (mounted) setState(() {});
    widget.deleteCallback();
  }

  Future<void> _exportar() async {
    Telemetry.tap('pack.export');
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(content: Text("Preparando la exportación…")));
    final error = await exportarPackSeguro(widget.pack);
    if (error == null) return;
    messenger.hideCurrentSnackBar();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => ErrorDialog(
        title: "No se pudo exportar",
        message: "Revisa que el pack tenga todos sus stickers y que haya espacio libre.",
        details: error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final pack = widget.pack;
    final total = pack.stickers.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(pack.title),
        actions: [
          IconButton.filledTonal(tooltip: l.export, onPressed: _exportar, icon: const Icon(Icons.share)),
          PopupMenuButton<String>(
            onSelected: (accion) async {
              switch (accion) {
                case 'editar':
                  await editarPack(context, pack);
                  _refrescar();
                case 'duplicar':
                  await duplicarPackConAviso(ScaffoldMessenger.of(context), pack, () => widget.deleteCallback());
                case 'borrar':
                  await borrarPackConConfirmacion(context, pack, () {
                        widget.deleteCallback();
                        homeState?.update();
                      },
                      alConfirmar: () => Navigator.of(context).pop());
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'editar', child: Text(l.edit)),
              PopupMenuItem(value: 'duplicar', child: Text(l.duplicate)),
              PopupMenuItem(value: 'borrar', child: Text(l.delete)),
            ],
          ),
        ],
      ),
      body: MesaPunteada(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Text(
                  "${resumenStickers(total)} · ${pack.author}",
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
              Expanded(
                child: StickerSheet(
                  pack,
                  onSticker: (index) {
                    Telemetry.tap('pack.sticker');
                    showDialog(context: context, builder: (_) => EditStickerDialog(pack, index))
                        .then((_) => _refrescar());
                  },
                  onAdd: () => _createSticker(total),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: FilledButton.icon(
                  icon: const Icon(Icons.send),
                  onPressed: total < 3
                      ? null
                      : () {
                          Telemetry.tap('pack.whatsapp');
                          sendToWhatsappWithErrorHandling(pack, context);
                        },
                  label: Text(total < 3 ? l.youNeedAtLeast3Stickers : l.addToWhatsapp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createSticker(int index) async {
    Telemetry.tap('pack.add_sticker');
    try {
      // Images, GIFs and videos alike: the router picks the right pipeline and pack type.
      final plazas = plazasLibres(widget.pack.stickers.length);
      if (plazas >= 2) {
        final medias = await ImagePicker().pickMultipleMedia(limit: plazas);
        if (medias.isEmpty || !mounted) return;
        final sel = recortarSeleccion(medias.map((m) => m.path).toList(), plazas);
        if (sel.omitidos > 0) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text("Se usarán las primeras ${sel.aceptados.length}; el pack admite 30")));
        }
        StickerPack? otro;
        await procesarLote(
          rutas: sel.aceptados,
          plazas: () => plazasLibres(widget.pack.stickers.length),
          anadir: (ruta) async {
            if (!mounted) return false;
            final t = await addMediaToPack(context, widget.pack, ruta);
            if (t != null && t != widget.pack) otro = t;
            if (mounted) setState(() {});
            return t != null;
          },
          continuarTrasFallo: (restantes) async {
            if (!mounted) return false;
            final r = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text("¿Seguir con las $restantes restantes?"),
                actions: [
                  TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("Parar")),
                  FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text("Seguir")),
                ],
              ),
            );
            return r == true;
          },
        );
        homeState?.update();
        if (otro != null) {
          navigatorKey.currentState?.pushNamed(StickerPackPage.routeName, arguments: otro);
        }
        if (mounted) setState(() {});
        return;
      }
      final XFile? media = await ImagePicker().pickMedia();
      if (media == null) return;
      if (!mounted) return;
      final target = await addMediaToPack(context, widget.pack, media.path);
      if (target != null && target != widget.pack) {
        // The media needed another type of pack: show where it ended up.
        homeState?.update();
        navigatorKey.currentState?.pushNamed(StickerPackPage.routeName, arguments: target);
      }
      if (mounted) setState(() {});
    } on Exception catch (e, st) {
      Telemetry.error('PackPage', 'No se pudo añadir el sticker', e, st);
      if (mounted) {
        showDialog(
            context: context,
            builder: (context) {
              return ErrorDialog(
                title: AppLocalizations.of(context)!.couldntLoadMedia,
                message: e.toString(),
              );
            });
      }
    }
  }
}
