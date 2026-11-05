import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:habloom/features/backup/domain/backup_files.dart';

/// [BackupFiles] on the system pickers through `file_picker`.
///
/// On Android both go through the Storage Access Framework, so the user can
/// choose local storage, Drive or any other provider without a storage
/// permission. Picking accepts any file type: providers report JSON with
/// different MIME types, and the content is validated anyway.
final class FilePickerBackupFiles implements BackupFiles {
  const new();

  @override
  Future<bool> save(String fileName, List<int> bytes) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: Uint8List.fromList(bytes),
      mimeType: 'application/json',
    );
    return uri != null;
  }

  @override
  Future<List<int>?> pick() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    return await file.readAsBytes();
  }
}
