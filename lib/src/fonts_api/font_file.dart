import 'dart:io';
import 'dart:typed_data';

int _copias = 0;

/// Deja [file] con la fuente completa. Escribe en un temporal y lo renombra, para que
/// ni un cierre a medias ni otra copia simultánea dejen un fichero vacío que el editor no puede leer.
Future<void> asegurarFuente(File file, Future<ByteData> Function() cargar) async {
  if (await file.exists() && await file.length() > 0) return;
  final data = await cargar();
  final tmp = File("${file.path}.${_copias++}.tmp");
  await tmp.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
  await tmp.rename(file.path);
}
