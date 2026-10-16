// Checks that lib/l10n/app_pt.arb and lib/l10n/app_en.arb define the same
// message keys. Exits with code 1 and prints the difference when they don't.
//
// Usage: dart run tool/check_arb_parity.dart
import 'dart:convert';
import 'dart:io';

const _ptPath = 'lib/l10n/app_pt.arb';
const _enPath = 'lib/l10n/app_en.arb';

/// Keys present in one ARB file but not the other.
class ArbKeyDiff {
  const new({required this.missingInEn, required this.missingInPt});

  /// Keys in `app_pt.arb` that `app_en.arb` lacks.
  final List<String> missingInEn;

  /// Keys in `app_en.arb` that `app_pt.arb` lacks.
  final List<String> missingInPt;

  bool get isEmpty => missingInEn.isEmpty && missingInPt.isEmpty;

  String describe() => [
    if (missingInEn.isNotEmpty)
      'app_en.arb is missing: ${missingInEn.join(', ')}',
    if (missingInPt.isNotEmpty)
      'app_pt.arb is missing: ${missingInPt.join(', ')}',
  ].join('\n');
}

/// Compares the top-level message keys of two decoded ARB files, ignoring
/// `@`-prefixed metadata entries (and everything nested inside them).
ArbKeyDiff arbKeyDiff(Map<String, Object?> pt, Map<String, Object?> en) {
  Set<String> messageKeys(Map<String, Object?> arb) =>
      arb.keys.where((key) => !key.startsWith('@')).toSet();

  final ptKeys = messageKeys(pt);
  final enKeys = messageKeys(en);
  return ArbKeyDiff(
    missingInEn: (ptKeys.difference(enKeys).toList()..sort()),
    missingInPt: (enKeys.difference(ptKeys).toList()..sort()),
  );
}

Map<String, Object?> _readArb(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

void main() {
  final diff = arbKeyDiff(_readArb(_ptPath), _readArb(_enPath));
  if (diff.isEmpty) {
    stdout.writeln('ARB files have the same keys.');
    return;
  }
  stderr
    ..writeln('ARB key mismatch between $_ptPath and $_enPath:')
    ..writeln(diff.describe());
  exitCode = 1;
}
