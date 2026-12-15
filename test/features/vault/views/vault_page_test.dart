import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/app_setting_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/core/database/repositories/app_setting_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/note_repository_impl.dart';
import 'package:keysi_notes/core/database/seeder/database_seeder.dart';
import 'package:keysi_notes/core/security/pin_hasher.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/shared/views/components/note_item.dart';
import 'package:keysi_notes/features/shared/views/components/notes_searchbar.dart';
import 'package:keysi_notes/features/shared/views/components/numeric_keypad.dart';
import 'package:keysi_notes/features/shared/views/components/pin_input.dart';
import 'package:keysi_notes/features/shared/views/components/selection_bottom_action_bar.dart';
import 'package:keysi_notes/features/shared/views/components/shake_widget.dart';
import 'package:keysi_notes/features/vault/bloc/vault_bloc.dart';
import 'package:keysi_notes/features/vault/domain/entities/vault_attempt_record.dart';
import 'package:keysi_notes/features/vault/views/pages/vault_page.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  group('VaultPage UI & PIN Error Feedback', () {
    late AppDatabase db;
    late AppSettingRepository appSettingRepository;
    late NoteRepository noteRepository;

    setUpAll(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    });

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final AppSettingsDao appSettingDao = AppSettingsDao(db);
      final NoteDao noteDao = NoteDao(db);

      appSettingRepository = AppSettingRepositoryImpl(
        appSettingDao,
        PinHasher(),
      );
      noteRepository = NoteRepositoryImpl(noteDao);

      final DatabaseSeeder seeder = DatabaseSeeder(
        appSettingRepository: appSettingRepository,
      );
      await seeder.seed();

      await noteRepository.addNote(
        'Morning Routine',
        'Public note 1',
        NoteType.text,
      );
      await noteRepository.addNote(
        'Weekly Goals',
        'Public note 2',
        NoteType.text,
      );

      final List<String> privateIds = <String>[
        await noteRepository.addNote(
          'Private Journal',
          'Personal thoughts and reflections.',
          NoteType.text,
        ),
        await noteRepository.addNote(
          'Private Ideas',
          'Private ideas.',
          NoteType.text,
        ),
        await noteRepository.addNote(
          'Private Planning',
          'Personal plans.',
          NoteType.text,
        ),
        await noteRepository.addNote(
          'Private Reference',
          'Private reference.',
          NoteType.text,
        ),
        await noteRepository.addNote(
          'Private Reminder',
          'Private reminder.',
          NoteType.text,
        ),
      ];
      await noteRepository.hideNotes(privateIds);
    });

    tearDown(() async {
      await db.close();
    });

    Widget createTestWidget() {
      return MultiRepositoryProvider(
        providers: <RepositoryProvider<dynamic>>[
          RepositoryProvider<AppSettingRepository>.value(
            value: appSettingRepository,
          ),
          RepositoryProvider<NoteRepository>.value(value: noteRepository),
        ],
        child: const MaterialApp(home: VaultPage()),
      );
    }

    Future<void> enterPin(WidgetTester tester, String pin) async {
      for (final String char in pin.split('')) {
        await tester.tap(find.text(char));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets(
      'renders locked PIN entry view initially without folder navigation',
      (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        expect(find.text('Secret Vault'), findsNWidgets(2));
        expect(
          find.text('Enter the 4-digit PIN to view hidden notes'),
          findsOneWidget,
        );
        expect(find.byType(PinInput), findsOneWidget);
        expect(find.byType(NumericKeypad), findsOneWidget);
        expect(find.byType(ShakeWidget), findsOneWidget);

        expect(find.byType(Drawer), findsNothing);
        expect(find.text('FOLDERS'), findsNothing);
      },
    );

    testWidgets(
      'incorrect PIN displays error, clears entered PIN, and triggers shake',
      (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        await enterPin(tester, '9999');
        await tester.pumpAndSettle();

        expect(find.textContaining('Incorrect PIN.'), findsOneWidget);
        expect(find.textContaining('2 attempts remaining.'), findsOneWidget);

        final PinInput pinInput = tester.widget<PinInput>(
          find.byType(PinInput),
        );
        expect(pinInput.enteredDigits, equals(0));

        await tester.tap(find.text('1'));
        await tester.pump();

        expect(find.textContaining('Incorrect PIN.'), findsNothing);
      },
    );

    testWidgets('consecutive failed attempts update attempts remaining', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await enterPin(tester, '1111');
      await tester.pumpAndSettle();
      expect(find.textContaining('2 attempts remaining.'), findsOneWidget);

      await enterPin(tester, '2222');
      await tester.pumpAndSettle();
      expect(find.textContaining('1 attempt remaining.'), findsOneWidget);

      await enterPin(tester, '3333');
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Too many incorrect attempts'),
        findsOneWidget,
      );

      final NumericKeypad keypad = tester.widget<NumericKeypad>(
        find.byType(NumericKeypad),
      );
      expect(keypad.enabled, isFalse);
    });

    testWidgets('correct PIN unlocks vault and displays only private notes', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await enterPin(tester, '0000');
      await tester.pumpAndSettle();

      expect(find.byType(NotesSearchbar), findsOneWidget);
      expect(find.byType(NoteItem), findsNWidgets(5));

      expect(find.text('Private Journal'), findsOneWidget);
      expect(find.text('Private Ideas'), findsOneWidget);
      expect(find.text('Private Planning'), findsOneWidget);
      expect(find.text('Private Reference'), findsOneWidget);
      expect(find.text('Private Reminder'), findsOneWidget);

      expect(find.text('Morning Routine'), findsNothing);
      expect(find.text('Weekly Goals'), findsNothing);

      expect(find.byType(Drawer), findsNothing);
      expect(find.text('FOLDERS'), findsNothing);
    });

    testWidgets('search filters private notes and clears correctly', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await enterPin(tester, '0000');
      await tester.pumpAndSettle();

      expect(find.byType(NoteItem), findsNWidgets(5));

      final Finder searchField = find.byType(TextField);
      await tester.enterText(searchField, 'Journal');
      await tester.pumpAndSettle();

      expect(find.text('Private Journal'), findsOneWidget);
      expect(find.text('Private Ideas'), findsNothing);
      expect(find.byType(NoteItem), findsOneWidget);

      await tester.enterText(searchField, 'NonExistentNote12345');
      await tester.pumpAndSettle();

      expect(find.byType(NoteItem), findsNothing);
      expect(find.text('No matching notes'), findsOneWidget);
      expect(
        find.text('No private notes match "NonExistentNote12345"'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();

      expect(find.byType(NoteItem), findsNWidgets(5));
    });

    testWidgets('locking the vault returns to PIN entry and clears notes', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await enterPin(tester, '0000');
      await tester.pumpAndSettle();

      expect(find.byType(NoteItem), findsNWidgets(5));

      expect(find.byTooltip('Lock Vault'), findsNothing);

      final Finder backButton = find.byTooltip('Back');
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Enter the 4-digit PIN to view hidden notes'),
        findsOneWidget,
      );
      expect(find.byType(PinInput), findsOneWidget);
      expect(find.byType(NoteItem), findsNothing);
      expect(find.byType(NotesSearchbar), findsNothing);
    });

    testWidgets(
      'long-press enters selection mode and tapping toggles selection',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        await enterPin(tester, '0000');
        await tester.pumpAndSettle();

        expect(find.byType(NoteItem), findsNWidgets(5));
        expect(find.byType(SelectionBottomActionBar), findsOneWidget);

        await tester.longPress(find.text('Private Journal'));
        await tester.pumpAndSettle();

        expect(find.text('1 selected'), findsOneWidget);

        await tester.tap(find.text('Private Ideas'));
        await tester.pumpAndSettle();
        expect(find.text('2 selected'), findsOneWidget);

        await tester.tap(find.text('Private Journal'));
        await tester.pumpAndSettle();
        expect(find.text('1 selected'), findsOneWidget);

        await tester.tap(find.byIcon(LucideIcons.checkCheck600));
        await tester.pumpAndSettle();
        expect(find.text('5 selected'), findsOneWidget);

        await tester.tap(find.byIcon(LucideIcons.x600));
        await tester.pumpAndSettle();

        expect(find.text('1 selected'), findsNothing);
        expect(find.text('5 selected'), findsNothing);
        expect(find.text('Secret Vault'), findsOneWidget);
      },
    );

    testWidgets('folder labels are suppressed on NoteItem in the vault', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await enterPin(tester, '0000');
      await tester.pumpAndSettle();

      final Iterable<NoteItem> noteItems = tester.widgetList<NoteItem>(
        find.byType(NoteItem),
      );
      expect(noteItems.length, equals(5));

      for (final NoteItem item in noteItems) {
        expect(item.showFolderLabel, isFalse);
      }
    });

    testWidgets(
      'move to public button restores selected hidden notes to public notes',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final int initialPublicCount =
            (await noteRepository.getPublicNotes()).length;

        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        await enterPin(tester, '0000');
        await tester.pumpAndSettle();

        expect(find.byType(NoteItem), findsNWidgets(5));

        await tester.longPress(find.text('Private Journal'));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.moveToPublicAction), findsOneWidget);

        await tester.tap(find.text(AppStrings.moveToPublicAction));
        await tester.pumpAndSettle();

        expect(find.text('Private Journal'), findsNothing);
        expect(find.byType(NoteItem), findsNWidgets(4));
        expect(find.text('1 selected'), findsNothing);

        final int updatedPublicCount =
            (await noteRepository.getPublicNotes()).length;
        expect(updatedPublicCount, equals(initialPublicCount + 1));
      },
    );

    testWidgets(
      'remembers failed attempts across leaving vault and app restart, and resets after 24 hours',
      (WidgetTester tester) async {
        DateTime currentTime = DateTime(2026, 12, 13, 10);
        VaultBloc createTimedBloc(AppSettingRepository repo) {
          return VaultBloc(
            appSettingRepository: repo,
            noteRepository: noteRepository,
            clock: () => currentTime,
          );
        }

        final VaultBloc firstVisitBloc = createTimedBloc(appSettingRepository);
        addTearDown(firstVisitBloc.close);

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: <RepositoryProvider<dynamic>>[
              RepositoryProvider<AppSettingRepository>.value(
                value: appSettingRepository,
              ),
              RepositoryProvider<NoteRepository>.value(value: noteRepository),
            ],
            child: BlocProvider<VaultBloc>.value(
              value: firstVisitBloc,
              child: const MaterialApp(home: VaultPage()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await enterPin(tester, '9999');
        await tester.pumpAndSettle();
        expect(find.textContaining('2 attempts remaining.'), findsOneWidget);

        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
        await tester.pumpAndSettle();

        currentTime = currentTime.add(const Duration(hours: 2));
        final AppSettingRepository restartedRepository =
            AppSettingRepositoryImpl(AppSettingsDao(db), PinHasher());
        final VaultBloc secondVisitBloc = createTimedBloc(restartedRepository);
        addTearDown(secondVisitBloc.close);

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: <RepositoryProvider<dynamic>>[
              RepositoryProvider<AppSettingRepository>.value(
                value: restartedRepository,
              ),
              RepositoryProvider<NoteRepository>.value(value: noteRepository),
            ],
            child: BlocProvider<VaultBloc>.value(
              value: secondVisitBloc,
              child: const MaterialApp(home: VaultPage()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('2 attempts remaining.'), findsOneWidget);

        await enterPin(tester, '8888');
        await tester.pumpAndSettle();
        expect(find.textContaining('1 attempt remaining.'), findsOneWidget);

        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
        await tester.pumpAndSettle();

        currentTime = currentTime.add(const Duration(hours: 24));
        final AppSettingRepository after24hRepository =
            AppSettingRepositoryImpl(AppSettingsDao(db), PinHasher());
        final VaultBloc after24hBloc = createTimedBloc(after24hRepository);
        addTearDown(after24hBloc.close);

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: <RepositoryProvider<dynamic>>[
              RepositoryProvider<AppSettingRepository>.value(
                value: after24hRepository,
              ),
              RepositoryProvider<NoteRepository>.value(value: noteRepository),
            ],
            child: BlocProvider<VaultBloc>.value(
              value: after24hBloc,
              child: const MaterialApp(home: VaultPage()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('remaining'), findsNothing);

        await enterPin(tester, '7777');
        await tester.pumpAndSettle();
        expect(find.textContaining('2 attempts remaining.'), findsOneWidget);
      },
    );

    testWidgets(
      'persists active lockout countdown when leaving and returning to vault',
      (WidgetTester tester) async {
        DateTime currentTime = DateTime(2026, 12, 13, 12);

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: <RepositoryProvider<dynamic>>[
              RepositoryProvider<AppSettingRepository>.value(
                value: appSettingRepository,
              ),
              RepositoryProvider<NoteRepository>.value(value: noteRepository),
            ],
            child: BlocProvider<VaultBloc>(
              create: (_) => VaultBloc(
                appSettingRepository: appSettingRepository,
                noteRepository: noteRepository,
                clock: () => currentTime,
              ),
              child: const MaterialApp(home: VaultPage()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await enterPin(tester, '1111');
        await tester.pumpAndSettle();
        await enterPin(tester, '2222');
        await tester.pumpAndSettle();
        await enterPin(tester, '3333');
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Too many incorrect attempts'),
          findsOneWidget,
        );

        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
        await tester.pumpAndSettle();

        currentTime = currentTime.add(const Duration(seconds: 10));
        final AppSettingRepository reloadedRepo = AppSettingRepositoryImpl(
          AppSettingsDao(db),
          PinHasher(),
        );

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: <RepositoryProvider<dynamic>>[
              RepositoryProvider<AppSettingRepository>.value(
                value: reloadedRepo,
              ),
              RepositoryProvider<NoteRepository>.value(value: noteRepository),
            ],
            child: BlocProvider<VaultBloc>(
              create: (_) => VaultBloc(
                appSettingRepository: reloadedRepo,
                noteRepository: noteRepository,
                clock: () => currentTime,
              ),
              child: const MaterialApp(home: VaultPage()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Too many incorrect attempts'),
          findsOneWidget,
        );
        final NumericKeypad keypad = tester.widget<NumericKeypad>(
          find.byType(NumericKeypad),
        );
        expect(keypad.enabled, isFalse);

        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'successful unlock resets failed attempt count across relock and restart',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        await enterPin(tester, '1111');
        await tester.pumpAndSettle();
        expect(find.textContaining('2 attempts remaining.'), findsOneWidget);

        await enterPin(tester, '2222');
        await tester.pumpAndSettle();
        expect(find.textContaining('1 attempt remaining.'), findsOneWidget);

        await enterPin(tester, '0000');
        await tester.pumpAndSettle();
        expect(find.byType(NoteItem), findsNWidgets(5));
        expect(
          await appSettingRepository.getVaultAttemptRecord(),
          equals(VaultAttemptRecord.empty),
        );

        await tester.tap(find.byTooltip(AppStrings.backTooltip));
        await tester.pumpAndSettle();
        expect(find.textContaining('remaining'), findsNothing);

        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
        await tester.pumpAndSettle();

        final AppSettingRepository restartedRepo = AppSettingRepositoryImpl(
          AppSettingsDao(db),
          PinHasher(),
        );
        expect(
          await restartedRepo.getVaultAttemptRecord(),
          equals(VaultAttemptRecord.empty),
        );

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: <RepositoryProvider<dynamic>>[
              RepositoryProvider<AppSettingRepository>.value(
                value: restartedRepo,
              ),
              RepositoryProvider<NoteRepository>.value(value: noteRepository),
            ],
            child: const MaterialApp(home: VaultPage()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('remaining'), findsNothing);

        await enterPin(tester, '9999');
        await tester.pumpAndSettle();
        expect(find.textContaining('2 attempts remaining.'), findsOneWidget);
      },
    );

    test(
      'successful unlock immediately on startup clears persisted failed attempts without cache race',
      () async {
        await appSettingRepository.saveVaultAttemptRecord(
          VaultAttemptRecord(
            failedAttempts: 2,
            windowStartedAt: DateTime.now(),
          ),
        );

        final AppSettingRepository coldRepository = AppSettingRepositoryImpl(
          AppSettingsDao(db),
          PinHasher(),
        );
        final VaultBloc bloc = VaultBloc(
          appSettingRepository: coldRepository,
          noteRepository: noteRepository,
        );
        addTearDown(bloc.close);

        bloc.add(const AttemptVaultUnlock(pin: '0000'));
        await bloc.stream.firstWhere((VaultState s) => s is VaultUnlocked);

        expect(
          await coldRepository.getVaultAttemptRecord(),
          equals(VaultAttemptRecord.empty),
        );

        final AppSettingRepository freshCheckRepo = AppSettingRepositoryImpl(
          AppSettingsDao(db),
          PinHasher(),
        );
        expect(
          await freshCheckRepo.getVaultAttemptRecord(),
          equals(VaultAttemptRecord.empty),
        );
      },
    );
  });
}
