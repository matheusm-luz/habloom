import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/backup/data/file_picker_backup_files.dart';

final class _PickedFile extends PlatformFile {
  new(this._bytes);

  final Uint8List _bytes;

  @override
  String get name => 'habloom-backup-2026-11-03.json';

  @override
  Uri get uri => Uri.parse('content://provider/backup');

  @override
  Never get xFile => throw UnimplementedError();

  @override
  int? lengthSync() => _bytes.length;

  @override
  Future<int?> length() async => _bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => _bytes;

  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(_bytes);
}

final class _FakePlatform extends FilePickerPlatform {
  Uri? saveResult;
  PlatformFile? pickResult;
  Exception? error;

  String? savedName;
  Uint8List? savedBytes;
  String? savedMimeType;
  FileType? pickedType;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    void Function(FilePickerStatus)? onFileSaving,
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    savedName = fileName;
    savedBytes = bytes;
    savedMimeType = mimeType;
    if (error case final e?) throw e;
    return saveResult;
  }

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    void Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    pickedType = type;
    if (error case final e?) throw e;
    return pickResult;
  }
}

void main() {
  late FilePickerPlatform original;
  late _FakePlatform platform;
  const files = FilePickerBackupFiles();

  setUp(() {
    original = FilePickerPlatform.instance;
    platform = _FakePlatform();
    FilePickerPlatform.instance = platform;
  });
  tearDown(() => FilePickerPlatform.instance = original);

  group('save', () {
    test('passes the name and bytes as JSON and reports saved', () async {
      platform.saveResult = Uri.parse('content://provider/doc/1');

      final saved = await files.save('habloom-backup-2026-11-03.json', [
        123,
        125,
      ]);

      expect(saved, isTrue);
      expect(platform.savedName, 'habloom-backup-2026-11-03.json');
      expect(platform.savedBytes, [123, 125]);
      expect(platform.savedMimeType, 'application/json');
    });

    test('a null uri is a cancel', () async {
      expect(await files.save('a.json', [1]), isFalse);
    });

    test('errors propagate', () async {
      platform.error = Exception('disk full');

      await expectLater(files.save('a.json', [1]), throwsException);
    });
  });

  group('pick', () {
    test('picks any file type and returns its bytes', () async {
      platform.pickResult = _PickedFile(Uint8List.fromList([1, 2, 3]));

      expect(await files.pick(), [1, 2, 3]);
      expect(platform.pickedType, FileType.any);
    });

    test('a cancel returns null', () async {
      expect(await files.pick(), isNull);
    });

    test('errors propagate', () async {
      platform.error = Exception('no access');

      await expectLater(files.pick(), throwsException);
    });
  });
}
