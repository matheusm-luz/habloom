/// The system file pickers a backup goes through.
abstract interface class BackupFiles {
  /// Lets the user choose where to save [bytes], suggesting [fileName].
  /// Returns `true` once written, `false` if the user cancelled. Throws if
  /// writing fails.
  Future<bool> save(String fileName, List<int> bytes);

  /// Lets the user choose a file and returns its bytes, or `null` if the user
  /// cancelled. Throws if the file cannot be read.
  Future<List<int>?> pick();
}
