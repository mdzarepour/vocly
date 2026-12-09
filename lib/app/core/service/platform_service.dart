import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class PlatformService {
  static const String _importTempName = 'vocly_import.json';

  Future<Uri?> saveBackupFromPath({required String path}) async {
    final bytes = await File(path).readAsBytes();
    return FilePicker.saveFile(
      dialogTitle: "Export Vocly words",
      fileName: "vocly_backup.json",
      bytes: bytes,
      type: FileType.custom,
      allowedExtensions: ["json"],
      mimeType: "application/json",
    );
  }

  Future<String?> pickBackupFilePath() async {
    final file = await FilePicker.pickFile(
      dialogTitle: "Select Vocly words",
      allowedExtensions: ["json"],
    );
    if (file == null) {
      return null;
    }
    final String? path = file.path;
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      return path;
    }
    final dir = await getTemporaryDirectory();
    final temp = File('${dir.path}/$_importTempName');
    if (await temp.exists()) await temp.delete();
    final sink = temp.openWrite();
    try {
      await sink.addStream(file.readAsByteStream());
    } finally {
      await sink.close();
    }
    return temp.path;
  }

  Future<void> clearImportTemp() async {
    try {
      final dir = await getTemporaryDirectory();
      final temp = File('${dir.path}/$_importTempName');
      if (await temp.exists()) await temp.delete();
    } catch (_) {}
  }
}
