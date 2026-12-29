import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/assistant/domain/ai_client.dart';
import '../../utils/exceptions/app_exception.dart';
import '../../utils/formatters/html_text.dart';

/// A file prepared for the AI: either an [attachment] (photo, PDF) or readable [text].
final class LoadedFile {
  const LoadedFile({this.attachment, this.text});
  final AiAttachment? attachment;
  final String? text;
}

/// Reads a file for the AI. The type comes from the content, not the name: providers reject a wrong one.
interface class AttachmentLoader {
  const AttachmentLoader();

  static const _maxImageBytes = 3500000;
  static const _maxPdfBytes = 30000000;
  static const _maxChars = 300000;

  Future<LoadedFile> load(String path, {String? name}) async {
    final Uint8List bytes;
    try {
      bytes = await File(path).readAsBytes();
    } on FileSystemException {
      throw const ImportException('The file could not be read.', code: ErrorCode.fileUnreadable);
    }
    return prepare(bytes, name ?? path.split(RegExp(r'[/\\]')).last);
  }

  Future<LoadedFile> prepare(Uint8List bytes, String name) async {
    final mime = sniff(bytes);
    if (mime == 'application/pdf') {
      if (bytes.length > _maxPdfBytes) {
        throw const ImportException('This PDF is too large.', code: ErrorCode.pdfTooLarge);
      }
      return LoadedFile(
        attachment: AiAttachment(name: name, mimeType: mime!, bytes: bytes),
      );
    }
    if (mime != null) {
      if (bytes.length <= _maxImageBytes) {
        return LoadedFile(
          attachment: AiAttachment(name: name, mimeType: mime, bytes: bytes),
        );
      }
      return LoadedFile(
        attachment: AiAttachment(name: name, mimeType: 'image/png', bytes: await _shrink(bytes)),
      );
    }
    String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      throw ImportException('$name is not a format the AI can read.', code: ErrorCode.fileFormat, args: [name]);
    }
    if (text.contains('\u0000')) {
      throw ImportException('$name is not a format the AI can read.', code: ErrorCode.fileFormat, args: [name]);
    }
    if (RegExp(r'<(html|body|table|div|p)\b', caseSensitive: false).hasMatch(text)) text = htmlToText(text);
    if (text.trim().isEmpty) {
      throw ImportException('$name is empty.', code: ErrorCode.fileEmpty, args: [name]);
    }
    if (text.length > _maxChars) {
      throw ImportException('$name is too long for the AI.', code: ErrorCode.fileTooLong, args: [name]);
    }
    return LoadedFile(text: text);
  }

  /// Image or PDF type from the first bytes; null for anything else.
  static String? sniff(Uint8List b) {
    bool at(int offset, List<int> sig) {
      if (b.length < offset + sig.length) return false;
      for (var i = 0; i < sig.length; i++) {
        if (b[offset + i] != sig[i]) return false;
      }
      return true;
    }

    if (at(0, const [0xFF, 0xD8, 0xFF])) return 'image/jpeg';
    if (at(0, const [0x89, 0x50, 0x4E, 0x47])) return 'image/png';
    if (at(0, ascii.encode('GIF8'))) return 'image/gif';
    if (at(0, ascii.encode('RIFF')) && at(8, ascii.encode('WEBP'))) return 'image/webp';
    if (at(0, ascii.encode('%PDF'))) return 'application/pdf';
    return null;
  }

  static Future<Uint8List> _shrink(Uint8List bytes) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (w, h) {
        const max = 1200;
        if (w <= max && h <= max) return ui.TargetImageSize(width: w, height: h);
        return w > h ? const ui.TargetImageSize(width: max) : const ui.TargetImageSize(height: max);
      },
    );
    final image = (await codec.getNextFrame()).image;
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    codec.dispose();
    return png!.buffer.asUint8List();
  }
}

final attachmentLoaderProvider = Provider<AttachmentLoader>((ref) => const AttachmentLoader());
