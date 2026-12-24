import 'package:stickers/src/telemetry/telemetry.dart';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_editor/image_editor.dart';
import 'package:stickers/src/constants.dart';
import 'package:stickers/src/data/load_store.dart';
import 'package:stickers/src/data/sticker.dart';
import 'package:stickers/src/data/sticker_validator.dart';
import 'package:stickers/src/globals.dart';
import 'package:stickers/src/mejoras/importar_robusto.dart';
import 'package:whatsapp_stickers_plus/whatsapp_stickers.dart';

class StickerPack {
  String title;
  String author;
  String id;
  String imageDataVersion;
  bool animated;
  String? publisherWebsite;
  String? privacyPolicyWebsite;
  String? licenseAgreementWebsite;
  List<Sticker> stickers;
  String? trayIcon;

  StickerPack(this.title, this.author, this.id, this.stickers, this.imageDataVersion, this.animated,
      {this.trayIcon, this.publisherWebsite, this.licenseAgreementWebsite, this.privacyPolicyWebsite});

  Future<void> sendToWhatsapp() =>
      Telemetry.measure('whatsapp_send', _sendToWhatsapp, {'stickers': stickers.length, 'animated': animated});

  Future<void> _sendToWhatsapp() async {
    if (stickers.isEmpty) throw Exception("No stickers!");

    // Imported animated stickers can exceed WhatsApp's 10 s limit: cut the extra frames.
    if (animated) {
      for (final s in stickers) {
        final f = File(s.source);
        if (!f.existsSync()) continue;
        final cut = truncateAnimatedWebp(f.readAsBytesSync());
        if (cut != null) f.writeAsBytesSync(cut);
      }
    }

    // WhatsApp only answers "handleStickerPackPreviewResult/failed"; name the offending sticker instead.
    final problems = <String>[];
    for (var i = 0; i < stickers.length; i++) {
      final p = validateStickerFile(stickers[i].source, animated: animated);
      if (p != null) problems.add("Sticker ${i + 1} (${stickers[i].source.split(RegExp(r'[\\/]')).last}): $p");
    }
    if (stickers.length < 3 || stickers.length > 30) {
      problems.add("A pack needs 3 to 30 stickers (has ${stickers.length})");
    }
    if (problems.isNotEmpty) throw Exception("WhatsApp would reject this pack:\n${problems.join('\n')}");

    ImageEditorOption scale = ImageEditorOption();
    scale.addOption(const ScaleOption(96, 96));
    scale.outputFormat = const OutputFormat.png();
    File? trayIconFile = await ImageEditor.editFileImageAndGetFile(
      file: File(trayIcon ?? stickers.first.source),
      imageEditorOption: scale,
    );
    trayIconFile = await trayIconFile!.rename("$packsDir/$id/tray.png");

    var stickerPack = WhatsappStickers(
      identifier: id,
      name: title,
      publisher: author,
      trayImageFileName: WhatsappStickerImage.fromFile(trayIconFile.path),
      imageDataVersion: imageDataVersion,
      publisherWebsite: publisherWebsite,
      privacyPolicyWebsite: privacyPolicyWebsite,
      licenseAgreementWebsite: licenseAgreementWebsite,
      animatedStickerPack: animated,
    );

    for (var sticker in stickers) {
      stickerPack.addSticker(sticker.getWhatsappStickerImage(), sticker.emojis);
    }

    debugPrint("Adding $title ($id)  v=$imageDataVersion to Whatsapp");
    await stickerPack.sendToWhatsApp();
  }

  /// Sube la versión del pack y lo guarda, para que WhatsApp reciba los cambios
  /// aunque se cierre la app justo después de editar.
  Future<void> onEdit() {
    imageDataVersion = versionSiguiente(imageDataVersion);
    return savePacks(packs);
  }

  Map<String, Object?> toJson() {
    return {
      "id": id,
      "title": title,
      "author": author,
      "imageDataVersion": imageDataVersion,
      "animated": animated,
      "stickers": stickers.map((sticker) => sticker.toJson()).toList(),
      "trayIcon": trayIcon,
      "publisherWebsite": publisherWebsite,
      "privacyPolicyWebsite": privacyPolicyWebsite,
      "licenseAgreementWebsite": licenseAgreementWebsite,
    };
  }

  factory StickerPack.fromJson(Map<String, dynamic> json) {
    return StickerPack(
      json["title"],
      json["author"],
      json["id"],
      (json["stickers"] as List).map((sticker) => Sticker.fromJson(sticker)).toList(),
      json["imageDataVersion"],
      json["animated"] ?? false,
      trayIcon: json["trayIcon"],
      publisherWebsite: json["publisherWebsite"],
      privacyPolicyWebsite: json["privacyPolicyWebsite"],
      licenseAgreementWebsite: json["licenseAgreementWebsite"],
    );
  }

  setTray(String source) {
    Directory parent = Directory("$packsDir/$id/");
    File output = File("$packsDir/$id/tray_${DateTime.now().millisecondsSinceEpoch}.webp");
    if (!parent.existsSync()) parent.createSync(recursive: true);
    File(source).copySync(output.path);
    trayIcon = output.path;
  }
}
