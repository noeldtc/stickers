import 'package:flutter/material.dart';
import 'package:stickers/generated/intl/app_localizations.dart';
import 'package:stickers/src/data/load_store.dart';
import 'package:stickers/src/dialogs/create_pack_dialog.dart';
import 'package:stickers/src/globals.dart';
import 'package:stickers/src/media_kind.dart';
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
  MediaKind? _kind;

  @override
  void initState() {
    super.initState();
    detectMediaKind(widget.mediaPath).then((kind) {
      if (mounted) setState(() => _kind = kind);
    });
  }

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
              final kind = _kind;
              final bloqueado = pack.stickers.length >= 30 ||
                  (kind != null && !packAcceptsMedia(animated: pack.animated, kind: kind));
              return Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(
                    opacity: bloqueado ? .35 : 1,
                    child: PackPile(pack,
                        index: index, onTap: bloqueado || kind == null ? null : () => _elegir(index)),
                  ),
                  if (bloqueado) const IgnorePointer(child: Center(child: Icon(Icons.lock, size: 40))),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _crearPack() {
    Telemetry.tap('select_pack.create');
    final animated = _kind == null ? null : _kind != MediaKind.image;
    showDialog(context: context, builder: (_) => CreatePackDialog(packs, animated: animated)).then((_) {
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
