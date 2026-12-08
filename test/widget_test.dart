import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:event_organizer/models/event.dart';
import 'package:event_organizer/models/image_upload.dart';

void main() {
  test('Event reads records that predate descriptions and file covers', () {
    final event = Event.fromMap({
      'title': 'Eventful',
      'date': '2026-12-10',
      'time': '09:00',
      'location': 'Львів',
    });

    expect(event.description, isEmpty);
    expect(event.coverPath, isNull);
    expect(event.coverType, EventCoverType.general);
    expect(event.toFields()['title'], 'Eventful');
  });

  testWidgets('ImageUpload accepts a decodable PNG', (tester) async {
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAIAAABLbSncAAAAEklEQVR4nGP8z4AdMOEQH6QSAM1BAQ/oQeJvAAAAAElFTkSuQmCC',
    );
    final image = await tester.runAsync(
      () => ImageUpload.fromBytes('cover.PNG', png),
    );
    expect(image?.contentType, 'image/png');
    expect(image?.extension, 'png');
  });

  test('ImageUpload rejects mismatched and oversized files', () async {
    final renamedText = Uint8List.fromList(utf8.encode('This is not an image'));
    await expectLater(
      ImageUpload.fromBytes('photo.jpg', renamedText),
      throwsFormatException,
    );
    await expectLater(
      ImageUpload.fromBytes('cover.png', Uint8List(ImageUpload.maxBytes + 1)),
      throwsFormatException,
    );
  });
}
