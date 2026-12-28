import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/imports/domain/import_kind.dart';

/// Picks and saves files through the Android system picker.
interface class FileService {
  const FileService();

  static const _textExt = {'json', 'csv', 'txt'};
  static const _mime = {
    'json': 'application/json',
    'csv': 'text/csv',
    'txt': 'text/plain',
    'pdf': 'application/pdf',
    'html': 'text/html',
    'htm': 'text/html',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  /// One file; text formats are decoded as UTF-8. Null when cancelled.
  Future<ImportSource?> pickOne() async {
    final files = await FilePicker.pickFiles();
    if (files.isEmpty) return null;
    final f = files.first;
    final ext = f.name.contains('.') ? f.name.split('.').last.toLowerCase() : '';
    String? text;
    if (_textExt.contains(ext)) {
      text = utf8.decode(await f.readAsBytes(), allowMalformed: true);
    }
    return ImportSource(name: f.name, path: f.path, text: text, mimeType: _mime[ext] ?? 'application/octet-stream');
  }

  /// Lets the user choose where to save. Returns false when cancelled.
  Future<bool> saveText(String fileName, String content, {String mimeType = 'application/json'}) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: Uint8List.fromList(utf8.encode(content)),
      mimeType: mimeType,
    );
    return uri != null;
  }
}

final fileServiceProvider = Provider<FileService>((ref) => const FileService());
