import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stickers/generated/intl/app_localizations.dart';
import 'package:stickers/src/data/load_store.dart';
import 'package:stickers/src/dialogs/create_pack_dialog.dart';
import 'package:stickers/src/dialogs/error_dialog.dart';
import 'package:stickers/src/globals.dart';
import 'package:stickers/src/pages/select_pack_page.dart';
import 'package:stickers/src/pages/sticker_pack_page.dart';
import 'package:stickers/src/telemetry/telemetry.dart';
import 'package:stickers/src/widgets/new_pack_tile.dart';
import 'package:stickers/src/widgets/pack_actions.dart';
import 'package:stickers/src/widgets/pack_pile.dart';
import 'package:stickers/src/widgets/pegatina.dart';

class StickerPacksPage extends StatefulWidget {
  const StickerPacksPage({super.key});

  static const routeName = "/";

  @override
  State<StickerPacksPage> createState() => StickerPacksPageState();
}

class StickerPacksPageState extends State<StickerPacksPage> {
  @override
  initState() {
    super.initState();
    homeState = this;
  }

  void update() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.yourPacks),
        actions: [
          IconButton.filledTonal(tooltip: l.import, onPressed: _importar, icon: const Icon(Icons.upload_file)),
          IconButton.filledTonal(
            tooltip: l.settings,
            onPressed: () {
              Telemetry.tap('packs.settings');
              Navigator.of(context).pushNamed("/settings");
            },
            icon: const Icon(Icons.settings),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: MesaPunteada(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (packs.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l.noPacks, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: rejillaDeMontones(context),
                  itemCount: packs.length + 1,
                  itemBuilder: (context, index) {
                    if (index == packs.length) return NewPackTile(onTap: _crearPack);
                    final pack = packs[index];
                    return PackPile(
                      pack,
                      key: ValueKey(pack.id),
                      index: index,
                      onTap: () async {
                        await Navigator.of(context).pushNamed(StickerPackPage.routeName, arguments: pack);
                        update();
                      },
                      onLongPress: () => menuDePack(context, pack, update),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: FilledButton.icon(
                  onPressed: _nuevoSticker,
                  icon: const Icon(Icons.add),
                  label: Text(l.pasteNewSticker),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Elegir primero la imagen (o vídeo) y después el pack donde se pega.
  Future<void> _nuevoSticker() async {
    Telemetry.tap('packs.new_sticker');
    try {
      final media = await ImagePicker().pickMedia();
      if (media == null || !mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(
        settings: const RouteSettings(name: SelectPackPage.routeName),
        builder: (_) => SelectPackPage(media.path),
      ));
      update();
    } on Exception catch (e, st) {
      Telemetry.error('PacksPage', 'No se pudo abrir el archivo', e, st);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) =>
            ErrorDialog(title: AppLocalizations.of(context)!.couldntLoadMedia, message: e.toString()),
      );
    }
  }

  void _crearPack() {
    Telemetry.tap('packs.create');
    showDialog(context: context, builder: (_) => CreatePackDialog(packs)).then((_) {
      savePacks(packs);
      update();
    });
  }

  Future<void> _importar() async {
    Telemetry.tap('packs.import');
    final result = await FilePicker.platform.pickFiles(
        type: FileType.any, allowMultiple: true, dialogTitle: AppLocalizations.of(context)!.selectPack);
    if (result == null) return;
    for (final f in result.files) {
      try {
        await importPack(File(f.path!));
        update();
      } catch (e, st) {
        Telemetry.error('ImportPack', 'No se pudo importar el pack', e, st);
        if (!mounted) return;
        showDialog(
            context: context,
            builder: (context) => ErrorDialog(
                title: AppLocalizations.of(context)!.couldntImportPack,
                message: AppLocalizations.of(context)!.checkPack));
      }
    }
    update();
  }
}
