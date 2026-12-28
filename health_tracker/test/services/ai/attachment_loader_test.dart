import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/services/files/attachment_loader.dart';
import 'package:health_tracker/utils/exceptions/app_exception.dart';

void main() {
  const loader = AttachmentLoader();
  Uint8List b(List<int> x) => Uint8List.fromList(x);

  test('the type comes from the content, not the name', () async {
    final png = await loader.prepare(b([0x89, 0x50, 0x4E, 0x47, 0]), 'photo.jpg');
    expect(png.attachment!.mimeType, 'image/png');
    final pdf = await loader.prepare(b(ascii.encode('%PDF-1.7')), 'x');
    expect(pdf.attachment!.isPdf, isTrue);
  });

  test('web pages become text, cells and rows kept apart', () async {
    const html =
        '<html><head><style>p{}</style></head><body><h1>Tag&nbsp;A</h1><table><tr><td>Kniebeuge</td><td>3 &times; 5</td></tr>'
        '<tr><td>&Uuml;bung</td><td>&#49;0</td></tr></table><script>alert(1)</script></body></html>';
    final f = await loader.prepare(b(utf8.encode(html)), 'plan.html');
    expect(f.text, 'Tag A\nKniebeuge | 3 × 5\nÜbung | 10');
  });

  test('other binary files and empty ones are refused', () async {
    await expectLater(loader.prepare(b([0xD0, 0xCF, 0x11, 0xE0, 0xFF]), 'a.doc'), throwsA(isA<ImportException>()));
    await expectLater(loader.prepare(b([]), 'a.txt'), throwsA(isA<ImportException>()));
  });
}
