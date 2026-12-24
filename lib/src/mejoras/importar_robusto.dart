import 'dart:io';

import 'package:stickers/src/data/sticker.dart';
import 'package:stickers/src/data/sticker_pack.dart';

/// Versión siguiente de un pack; si la actual no es numérica (p. ej. "1.0" en un pack importado) empieza en "1".
String versionSiguiente(String actual) {
  final n = int.tryParse(actual.trim());
  return n == null ? "1" : (n + 1).toString();
}

String _normaliza(String p) => p.replaceAll('\\', '/').replaceAll(RegExp(r'/+$'), '');

/// Borra el fichero importado y, solo si vive en su propia subcarpeta de `file_picker/<id>/`,
/// esa subcarpeta. Nunca borra la carpeta que lo contiene en otros casos (p. ej. la caché raíz
/// de la app donde el sistema deja los ficheros compartidos). No lanza errores.
Future<void> limpiarOrigenImportado(File f) async {
  try {
    if (await f.exists()) await f.delete();
  } catch (_) {}
  try {
    final padre = _normaliza(f.parent.path);
    final partes = padre.split('/');
    if (partes.length >= 2 && partes[partes.length - 2] == 'file_picker') {
      await f.parent.delete(recursive: true);
    }
  } catch (_) {}
}

/// Ordena por nombre de fichero en orden natural ("2.webp" antes que "10.webp").
List<T> ordenarPorNombre<T extends FileSystemEntity>(Iterable<T> entradas) {
  String nombre(T e) => _normaliza(e.path).split('/').last.toLowerCase();
  int cmp(String a, String b) {
    final ra = RegExp(r'\d+|\D+').allMatches(a).map((m) => m[0]!).toList();
    final rb = RegExp(r'\d+|\D+').allMatches(b).map((m) => m[0]!).toList();
    for (var i = 0; i < ra.length && i < rb.length; i++) {
      final na = int.tryParse(ra[i]), nb = int.tryParse(rb[i]);
      final c = (na != null && nb != null) ? na.compareTo(nb) : ra[i].compareTo(rb[i]);
      if (c != 0) return c;
    }
    return ra.length.compareTo(rb.length);
  }

  return entradas.toList()..sort((a, b) => cmp(nombre(a), nombre(b)));
}

/// Convierte el `contents.json` de un backup de Stickify en packs, tolerando campos ausentes o nulos.
/// Los stickers cuyo fichero no existe se ignoran.
List<StickerPack> parsearStickify(Map<String, dynamic> json, String dir) {
  final resultado = <StickerPack>[];
  for (final p in (json["sticker_packs"] as List? ?? const [])) {
    final packJson = Map<String, dynamic>.from(p as Map);
    final stickers = <Sticker>[];
    for (final s in (packJson["stickers"] as List? ?? const [])) {
      final ruta = "$dir/${s["image_file"]}";
      if (s["image_file"] == null || !File(ruta).existsSync()) continue;
      final emojis = (s["emojis"] as List?)?.whereType<String>().toList() ?? <String>[];
      stickers.add(Sticker(ruta, emojis.isEmpty ? ["❤"] : emojis));
    }
    resultado.add(StickerPack(
      (packJson["name"] ?? "Pack").toString(),
      (packJson["publisher"] ?? "").toString(),
      (packJson["identifier"] ?? "pack_${DateTime.timestamp().millisecondsSinceEpoch}").toString(),
      stickers,
      (packJson["image_data_version"] ?? "1").toString(),
      packJson["animated_sticker_pack"] == true,
      publisherWebsite: packJson["publisher_website"] as String?,
      licenseAgreementWebsite: packJson["license_agreement_website"] as String?,
      privacyPolicyWebsite: packJson["privacy_policy_website"] as String?,
    ));
  }
  return resultado;
}

/// Borra el contenido de [dir] sin lanzar errores. Se salta las carpetas `pack_*` recientes
/// (una importación puede estar usándolas).
Future<void> limpiarCacheMedios(String dir, {Duration proteger = const Duration(minutes: 5)}) async {
  final d = Directory(dir);
  if (!await d.exists()) return;
  try {
    await for (final e in d.list(followLinks: false)) {
      try {
        final nombre = _normaliza(e.path).split('/').last;
        if (e is Directory && nombre.startsWith('pack_')) {
          final edad = DateTime.now().difference((await e.stat()).modified);
          if (edad < proteger) continue;
        }
        await e.delete(recursive: true);
      } catch (_) {}
    }
  } catch (_) {}
}
