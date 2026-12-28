import 'package:flutter/material.dart';
import 'package:stickers/generated/intl/app_localizations.dart';
import 'package:stickers/src/data/load_store.dart';
import 'package:stickers/src/dialogs/create_pack_dialog.dart';
import 'package:stickers/src/globals.dart';
import 'package:stickers/src/media_router.dart';
import 'package:stickers/src/pages/crop_page.dart';
import 'package:stickers/src/telemetry/telemetry.dart';
import 'package:stickers/src/widgets/new_pack_tile.dart';
import 'package:stickers/src/widgets/pack_pile.dart';
import 'package:stickers/src/widgets/pegatina.dart';

class SelectPackPage extends StatefulWidget {
  final String mediaPath;
  final MediaType type;

  const SelectPackPage(this.mediaPath, {this.type = MediaType.picture, super.key});

  static const routeName = "/selectPack";

  @override
  State<SelectPackPage> createState() => _SelectPackPageState();
}

class _SelectPackPageState extends State<SelectPackPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.selectStickerPack)),
      body: MesaPunteada(
        child: SafeArea(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: rejillaDeMontones(context),
            itemCount: packs.length + 1,
            itemBuilder: (context, index) {
              if (index == packs.length) return NewPackTile(onTap: _crearPack);
              final pack = packs[index];
              // Un pack de otro tipo sirve: el enrutador de medios ofrece uno del tipo correcto.
              final lleno = pack.stickers.length >= 30;
              return Opacity(
                opacity: lleno ? .4 : 1,
                child: PackPile(pack, index: index, onTap: lleno ? null : () => _elegir(index)),
              );
            },
          ),
        ),
      ),
    );
  }

  void _crearPack() {
    Telemetry.tap('select_pack.create');
    showDialog(context: context, builder: (_) => CreatePackDialog(packs)).then((_) {
      savePacks(packs);
      if (mounted) setState(() {});
    });
  }

  Future<void> _elegir(int index) async {
    Telemetry.tap('select_pack.pick');
    final target = await addMediaToPack(context, packs[index], widget.mediaPath);
    if (target == null || !mounted) return;
    final navigator = Navigator.of(context);
    navigator.pushNamedAndRemoveUntil("/", (route) => false);
    navigator.pushNamed("/pack", arguments: target);
  }
}
