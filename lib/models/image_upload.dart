import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';

class ImageUpload {
  const ImageUpload._(this.name, this.bytes, this.contentType);

  static const maxBytes = 5 * 1024 * 1024;

  final String name;
  final Uint8List bytes;
  final String contentType;
  String get extension => contentType == 'image/png' ? 'png' : 'jpg';

  static Future<ImageUpload?> pick() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'JPG або PNG',
          extensions: ['jpg', 'jpeg', 'png'],
          mimeTypes: ['image/jpeg', 'image/png'],
        ),
      ],
    );
    if (file == null) return null;
    final size = await file.length();
    if (size == 0 || size > maxBytes) {
      throw const FormatException(
        'Виберіть непорожній файл розміром до 5 МіБ.',
      );
    }
    return fromBytes(file.name, await file.readAsBytes());
  }

  static Future<ImageUpload> fromBytes(String name, Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > maxBytes) {
      throw const FormatException(
        'Виберіть непорожній файл розміром до 5 МіБ.',
      );
    }
    const pngHeader = [137, 80, 78, 71, 13, 10, 26, 10];
    final lowerName = name.toLowerCase();
    final isPng =
        lowerName.endsWith('.png') &&
        bytes.length >= pngHeader.length &&
        List.generate(
          pngHeader.length,
          (i) => i,
        ).every((i) => bytes[i] == pngHeader[i]);
    final isJpeg =
        (lowerName.endsWith('.jpg') || lowerName.endsWith('.jpeg')) &&
        bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff;
    if (!isPng && !isJpeg) {
      throw const FormatException('Виберіть зображення у форматі JPG або PNG.');
    }
    try {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 64);
      try {
        final frame = await codec.getNextFrame();
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
    } catch (_) {
      throw const FormatException(
        'Файл зображення пошкоджено або його не вдалося відкрити.',
      );
    }
    return ImageUpload._(name, bytes, isPng ? 'image/png' : 'image/jpeg');
  }
}
