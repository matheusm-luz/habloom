import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/settings/app_settings_providers.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/backup/application/backup_providers.dart';
import 'package:habloom/features/backup/data/drift_backup_store.dart';
import 'package:habloom/features/backup/domain/backup_codec.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_merge.dart';
import 'package:habloom/features/backup/domain/backup_store.dart';
import 'package:habloom/features/backup/presentation/backup_screen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../helpers/backup_fixtures.dart';
import '../../../helpers/fake_backup_files.dart';
import '../../../helpers/fake_clock.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

/// A [BackupStore] whose merge always fails, as a rolled-back transaction.
final class _FailingMergeStore implements BackupStore {
  const new(this._inner);

  final BackupStore _inner;

  @override
  Future<BackupSnapshot> snapshot() => _inner.snapshot();

  @override
  Future<Set<String>> habitIds() => _inner.habitIds();

  @override
  Future<BackupMergePlan> merge(BackupDocument document, DateTime now) async =>
      throw Exception('rolled back');
}

void main() {
  late AppDatabase db;
  late FakeBackupFiles files;
  late FakeClock clock;

  setUp(() {
    db = createTestDatabase();
    files = FakeBackupFiles();
    // Tuesday 2026-11-03 09:00 local.
    clock = FakeClock(DateTime(2026, 11, 3, 9));
  });

  Future<ProviderContainer> pumpScreen(
    WidgetTester tester, {
    Locale locale = const Locale('pt'),
  }) => pumpInApp(
    tester,
    const BackupScreen(),
    locale: locale,
    database: db,
    clock: clock,
    backupFiles: files,
  );

  /// Lets database work and the streams it feeds finish, a few rounds.
  Future<void> flush(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await settle(tester);
    }
  }

  Future<BackupSnapshot> rows(WidgetTester tester) async =>
      (await tester.runAsync(() => DriftBackupStore(db).snapshot()))!;

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );

  bool enabled(WidgetTester tester, Finder finder) =>
      tester.widget<ButtonStyleButton>(finder).onPressed != null;

  group('layout (AC1, AC2)', () {
    testWidgets('shows the title and both cards', (tester) async {
      await pumpScreen(tester);

      expect(find.widgetWithText(AppBar, 'Backup e dados'), findsOneWidget);
      expect(find.text('Backup automático'), findsOneWidget);
      expect(find.byIcon(LucideIcons.cloud), findsOneWidget);
      expect(
        find.text(
          'O Android pode guardar uma cópia do Habloom na sua conta Google e '
          'restaurá-la quando você trocar de celular. Isso é controlado nas '
          'configurações do sistema.',
        ),
        findsOneWidget,
      );
      expect(find.text('Backup manual'), findsOneWidget);
      expect(find.byIcon(LucideIcons.fileText), findsOneWidget);
      expect(
        find.text(
          'Salve todos os seus hábitos e check-ins em um arquivo. Use-o para '
          'restaurar seus dados em outro celular.',
        ),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(FilledButton, 'Exportar dados'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(OutlinedButton, 'Importar dados'),
        findsOneWidget,
      );
    });

    testWidgets('before any export it says so', (tester) async {
      await pumpScreen(tester);
      await flush(tester);

      expect(find.text('Você ainda não exportou seus dados.'), findsOneWidget);
    });

    testWidgets('shows the stored last export date', (tester) async {
      final container = await pumpScreen(tester);
      await tester.runAsync(
        () => container
            .read(appSettingsStoreProvider)
            .write(
              lastExportSettingKey,
              encodeLastExport(DateTime(2026, 11, 3, 9).toUtc()),
            ),
      );
      await flush(tester);

      expect(find.text('Último backup: 3 de nov. de 2026'), findsOneWidget);
    });
  });

  group('export (AC2, AC4, AC17)', () {
    testWidgets('saves the dated file, confirms and updates the date', (
      tester,
    ) async {
      await pumpScreen(tester);
      await flush(tester);

      await tester.tap(button('Exportar dados'));
      await flush(tester);

      expect(files.savedName, 'habloom-backup-2026-11-03.json');
      expect(find.text('Backup exportado.'), findsOneWidget);
      expect(find.text('Último backup: 3 de nov. de 2026'), findsOneWidget);
    });

    testWidgets('a cancel shows nothing and keeps the date', (tester) async {
      files.cancelSave = true;
      await pumpScreen(tester);
      await flush(tester);

      await tester.tap(button('Exportar dados'));
      await flush(tester);

      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Você ainda não exportou seus dados.'), findsOneWidget);
    });

    testWidgets('a failure shows the error and keeps the date', (tester) async {
      files.saveError = const FileSystemFailure();
      await pumpScreen(tester);
      await flush(tester);

      await tester.tap(button('Exportar dados'));
      await flush(tester);

      expect(
        find.text('Não foi possível exportar. Tente de novo.'),
        findsOneWidget,
      );
      expect(find.text('Você ainda não exportou seus dados.'), findsOneWidget);
    });

    testWidgets('while saving both buttons are disabled and show progress', (
      tester,
    ) async {
      final gate = Completer<void>();
      files.gate = gate;
      await pumpScreen(tester);
      await flush(tester);

      await tester.tap(button('Exportar dados'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();

      expect(find.text('Exportando dados'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(enabled(tester, button('Exportando dados')), isFalse);
      expect(enabled(tester, button('Importar dados')), isFalse);
      await tester.tap(button('Exportando dados'), warnIfMissed: false);
      await tester.pump();
      expect(files.saveCalls, 1);

      gate.complete();
      await flush(tester);
      expect(find.text('Backup exportado.'), findsOneWidget);
      expect(enabled(tester, button('Exportar dados')), isTrue);
      expect(enabled(tester, button('Importar dados')), isTrue);
    });
  });

  group('import (AC6, AC7, AC12, AC13, AC17)', () {
    final errors = <String, (String, String)>{
      'not a backup': ('hello', 'Esse arquivo não é um backup do Habloom.'),
      'a newer version': (
        '{"format": "habloom-backup", "version": 2}',
        'Esse backup foi feito por uma versão mais nova do Habloom. '
            'Atualize o app e tente de novo.',
      ),
      'a corrupt record': (
        BackupCodec.encode(sampleBackupDocument())
            .replaceFirst('"name": "Ler"', '"name": ""'),
        'Não foi possível ler esse backup. O arquivo pode estar corrompido.',
      ),
    };
    for (final MapEntry(key: name, value: (text, message)) in errors.entries) {
      testWidgets('$name → its message, no dialog, nothing written', (
        tester,
      ) async {
        files.pickText(text);
        await pumpScreen(tester);
        await flush(tester);

        await tester.tap(button('Importar dados'));
        await flush(tester);

        expect(find.text(message), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);
        expect((await rows(tester)).habits, isEmpty);
        expect(enabled(tester, button('Importar dados')), isTrue);
      });
    }

    testWidgets('an unreadable file → the generic import error', (
      tester,
    ) async {
      files.pickError = const FileSystemFailure();
      await pumpScreen(tester);
      await flush(tester);

      await tester.tap(button('Importar dados'));
      await flush(tester);

      expect(
        find.text('Não foi possível importar. Tente de novo.'),
        findsOneWidget,
      );
    });

    testWidgets('a cancelled pick shows nothing', (tester) async {
      await pumpScreen(tester);
      await flush(tester);

      await tester.tap(button('Importar dados'));
      await flush(tester);

      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('a valid file asks first; Cancelar changes nothing', (
      tester,
    ) async {
      files.pickText(BackupCodec.encode(sampleBackupDocument()));
      await pumpScreen(tester);
      await flush(tester);

      await tester.tap(button('Importar dados'));
      await flush(tester);

      expect(find.text('Importar backup?'), findsOneWidget);
      expect(
        find.text(
          'Backup de 3 de nov. de 2026 com 4 hábitos e 120 check-ins. '
          'Os dados serão mesclados com os deste celular; '
          'o que for mais recente prevalece.',
        ),
        findsOneWidget,
      );
      expect(enabled(tester, button('Exportar dados')), isFalse);

      await tester.tap(find.text('Cancelar'));
      await flush(tester);

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect((await rows(tester)).habits, isEmpty);
      expect(enabled(tester, button('Exportar dados')), isTrue);
      expect(enabled(tester, button('Importar dados')), isTrue);
    });

    testWidgets('dismissing the dialog by tapping outside cancels too', (
      tester,
    ) async {
      files.pickText(BackupCodec.encode(sampleBackupDocument()));
      await pumpScreen(tester);
      await flush(tester);
      await tester.tap(button('Importar dados'));
      await flush(tester);

      await tester.tapAt(const Offset(5, 5));
      await flush(tester);

      expect(find.byType(AlertDialog), findsNothing);
      expect((await rows(tester)).habits, isEmpty);
      expect(enabled(tester, button('Importar dados')), isTrue);
    });

    testWidgets('Importar merges and reports; a second import is up to date', (
      tester,
    ) async {
      files.pickText(BackupCodec.encode(sampleBackupDocument()));
      await pumpScreen(tester);
      await flush(tester);

      await tester.tap(button('Importar dados'));
      await flush(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Importar'));
      await flush(tester);

      expect(
        find.text('Backup importado: 5 hábitos e 122 check-ins atualizados.'),
        findsOneWidget,
      );
      expect((await rows(tester)).checkIns, hasLength(122));

      ScaffoldMessenger.of(tester.element(find.byType(BackupScreen)))
          .removeCurrentSnackBar();
      await tester.tap(button('Importar dados'));
      await flush(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Importar'));
      await flush(tester);

      expect(find.text('Seus dados já estavam atualizados.'), findsOneWidget);
    });

    testWidgets('a failing merge shows the generic import error (AC13)', (
      tester,
    ) async {
      files.pickText(BackupCodec.encode(sampleBackupDocument()));
      await pumpInApp(
        tester,
        const BackupScreen(),
        database: db,
        clock: clock,
        backupFiles: files,
        overrides: [
          backupStoreProvider.overrideWithValue(
            _FailingMergeStore(DriftBackupStore(db)),
          ),
        ],
      );
      await flush(tester);

      await tester.tap(button('Importar dados'));
      await flush(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Importar'));
      await flush(tester);

      expect(
        find.text('Não foi possível importar. Tente de novo.'),
        findsOneWidget,
      );
      expect((await rows(tester)).habits, isEmpty);
      expect(enabled(tester, button('Importar dados')), isTrue);
    });

    testWidgets('while picking both buttons are disabled and show progress', (
      tester,
    ) async {
      final gate = Completer<void>();
      files.gate = gate;
      await pumpScreen(tester);
      await flush(tester);

      await tester.tap(button('Importar dados'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();

      expect(find.text('Importando dados'), findsOneWidget);
      expect(enabled(tester, button('Exportar dados')), isFalse);
      expect(enabled(tester, button('Importando dados')), isFalse);

      gate.complete();
      await flush(tester);
      expect(enabled(tester, button('Importar dados')), isTrue);
    });
  });

  group('en-US (AC16)', () {
    testWidgets('the screen and dialog read in English', (tester) async {
      files.pickText(
        BackupCodec.encode(
          BackupDocument(
            exportedAt: sampleExportedAt,
            habits: [backupHabit(id: 'h')],
            checkIns: [
              backupCheckIn(
                id: 'c',
                habitId: 'h',
                date: LocalDate(2026, 11, 2),
              ),
            ],
          ),
        ),
      );
      await pumpScreen(tester, locale: const Locale('en'));
      await flush(tester);

      expect(find.widgetWithText(AppBar, 'Backup and data'), findsOneWidget);
      expect(find.text('Automatic backup'), findsOneWidget);
      expect(find.text('Manual backup'), findsOneWidget);
      expect(find.text("You haven't exported your data yet."), findsOneWidget);
      expect(find.text('Export data'), findsOneWidget);
      expect(find.text('Import data'), findsOneWidget);

      await tester.tap(button('Import data'));
      await flush(tester);
      expect(find.text('Import backup?'), findsOneWidget);
      expect(
        find.text(
          'Backup from Nov 3, 2026 with 1 habit and 1 check-in. '
          "The data will be merged with this phone's; "
          'whatever is most recent wins.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(TextButton, 'Import'));
      await flush(tester);
      expect(
        find.text('Backup imported: 1 habit and 1 check-in updated.'),
        findsOneWidget,
      );

      ScaffoldMessenger.of(tester.element(find.byType(BackupScreen)))
          .removeCurrentSnackBar();
      await tester.tap(button('Import data'));
      await flush(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Import'));
      await flush(tester);
      expect(find.text('Your data was already up to date.'), findsOneWidget);

      await tester.tap(button('Export data'));
      await flush(tester);
      expect(find.text('Last backup: Nov 3, 2026'), findsOneWidget);
    });
  });
}
