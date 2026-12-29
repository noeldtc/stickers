import 'package:flutter_test/flutter_test.dart';
import 'package:stickers/src/media_kind.dart';

void main() {
  test('videos y animaciones solo en packs animados, fotos solo en estáticos', () {
    for (final kind in [MediaKind.video, MediaKind.animatedImage]) {
      expect(packAcceptsMedia(animated: true, kind: kind), isTrue);
      expect(packAcceptsMedia(animated: false, kind: kind), isFalse);
    }
    expect(packAcceptsMedia(animated: false, kind: MediaKind.image), isTrue);
    expect(packAcceptsMedia(animated: true, kind: MediaKind.image), isFalse);
  });
}
