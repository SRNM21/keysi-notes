import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/app/package_app_info_service.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_info_service.dart';
import 'package:keysi_notes/core/utils/checklist_converter.dart';
import 'package:keysi_notes/features/calendar/bloc/add_reminder_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/notes/domain/entities/checklist_item.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/shared/utils/folder_utils.dart';
import 'package:keysi_notes/features/shared/utils/note_utils.dart';
import 'package:keysi_notes/features/shared/utils/selection_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  group('NoteUtils', () {
    final DateTime baseTime = DateTime(2026, 10, 10, 10);
    final List<Note> notes = <Note>[
      Note(
        id: '1',
        folderId: 'f1',
        title: 'Older Unpinned',
        content: 'Alpha beta alpha',
        type: NoteType.text,
        isPinned: false,
        isPrivate: false,
        createdAt: baseTime,
        updatedAt: baseTime,
      ),
      Note(
        id: '2',
        folderId: 'f2',
        title: 'Newer Unpinned',
        content: 'Gamma delta',
        type: NoteType.list,
        isPinned: false,
        isPrivate: false,
        createdAt: baseTime,
        updatedAt: baseTime.add(const Duration(hours: 2)),
      ),
      Note(
        id: '3',
        folderId: 'f1',
        title: 'Pinned Note',
        content: 'Beta release notes',
        type: NoteType.text,
        isPinned: true,
        isPrivate: false,
        createdAt: baseTime,
        updatedAt: baseTime.subtract(const Duration(hours: 1)),
      ),
    ];

    test('sort places pinned notes first then newest updatedAt first', () {
      final List<Note> sorted = NoteUtils.sort(notes);

      expect(sorted.map((Note n) => n.id).toList(), <String>['3', '2', '1']);
    });

    test('filter filters by folderId and query case-insensitively', () {
      final List<Note> filtered = NoteUtils.filter(
        notes: notes,
        folderId: 'f1',
        query: '  BETA ',
      );

      expect(filtered.map((Note n) => n.id).toList(), <String>['1', '3']);
    });

    test(
      'countMatches counts all non-overlapping matches in title and content',
      () {
        expect(NoteUtils.countMatches(note: notes.first, query: 'alpha'), 2);
        expect(NoteUtils.countMatches(note: notes.first, query: '   '), 0);
      },
    );

    test('editRoute returns typed edit path', () {
      expect(NoteUtils.editRoute(notes[0]), '/text/edit/1');
      expect(NoteUtils.editRoute(notes[1]), '/list/edit/2');
    });

    test(
      'checklist search matches item text without matching JSON metadata keys',
      () {
        final Note checklistNote = Note(
          id: '4',
          title: 'Groceries',
          content: ChecklistConverter.encode(<ChecklistItem>[
            ChecklistItem(text: 'Buy strawberries'),
            ChecklistItem(text: 'Matcha latte', isCompleted: true),
          ]),
          type: NoteType.list,
          isPinned: false,
          isPrivate: false,
          createdAt: baseTime,
          updatedAt: baseTime,
        );

        expect(
          NoteUtils.filter(
            notes: <Note>[checklistNote],
            folderId: null,
            query: 'strawberries',
          ),
          hasLength(1),
        );
        expect(
          NoteUtils.filter(
            notes: <Note>[checklistNote],
            folderId: null,
            query: 'isCompleted',
          ),
          isEmpty,
        );
        expect(
          NoteUtils.countMatches(note: checklistNote, query: 'matcha'),
          equals(1),
        );
        expect(
          NoteUtils.countMatches(note: checklistNote, query: 'false'),
          equals(0),
        );
      },
    );
  });

  group('PackageAppInfoService', () {
    test('formats short and full labels and caches platform lookup', () async {
      int calls = 0;
      final PackageAppInfoService service = PackageAppInfoService(
        loader: () async {
          calls++;
          return PackageInfo(
            appName: AppStrings.appTitle,
            packageName: 'com.greg.keysi_notes',
            version: '1.0.0',
            buildNumber: '7',
          );
        },
      );

      final AppVersionInfo first = await service.getVersionInfo();
      final AppVersionInfo second = await service.getVersionInfo();

      expect(calls, equals(1));
      expect(first, equals(second));
      expect(first.shortLabel, equals('Version 1.0.0'));
      expect(first.fullLabel, equals('Version 1.0.0 (7)'));

      const AppVersionInfo noBuild = AppVersionInfo(
        version: '2.1.0',
        buildNumber: '',
      );
      expect(noBuild.shortLabel, equals('Version 2.1.0'));
      expect(noBuild.fullLabel, equals('Version 2.1.0'));
    });
  });

  group('SelectionUtils', () {
    test('toggleItem adds and removes ids immutably', () {
      final Set<String> added = SelectionUtils.toggleItem(
        const <String>{},
        'a',
      );
      expect(added, <String>{'a'});

      final Set<String> removed = SelectionUtils.toggleItem(added, 'a');
      expect(removed, isEmpty);
    });

    test(
      'toggleAll selects all targets and unselects when all are selected',
      () {
        final Set<String> targets = <String>{'a', 'b'};

        final Set<String> selected = SelectionUtils.toggleAll(<String>{
          'a',
        }, targets);
        expect(selected, <String>{'a', 'b'});

        final Set<String> unselected = SelectionUtils.toggleAll(
          selected,
          targets,
        );
        expect(unselected, isEmpty);
      },
    );

    test(
      'areAllSelectedMatching checks predicate only over selected items',
      () {
        final List<({String id, bool pinned})> items =
            <({String id, bool pinned})>[
              (id: '1', pinned: true),
              (id: '2', pinned: false),
            ];

        expect(
          SelectionUtils.areAllSelectedMatching(
            items: items,
            selectedIds: const <String>{'1'},
            idSelector: (({String id, bool pinned}) e) => e.id,
            predicate: (({String id, bool pinned}) e) => e.pinned,
          ),
          isTrue,
        );
        expect(
          SelectionUtils.areAllSelectedMatching(
            items: items,
            selectedIds: const <String>{'1', '2'},
            idSelector: (({String id, bool pinned}) e) => e.id,
            predicate: (({String id, bool pinned}) e) => e.pinned,
          ),
          isFalse,
        );
        expect(
          SelectionUtils.areAllSelectedMatching(
            items: items,
            selectedIds: const <String>{},
            idSelector: (({String id, bool pinned}) e) => e.id,
            predicate: (({String id, bool pinned}) e) => e.pinned,
          ),
          isFalse,
        );
      },
    );
  });

  group('FolderUtils', () {
    test('createAllFolder builds synthetic All folder with note count', () {
      final Folder allFolder = FolderUtils.createAllFolder(12);

      expect(allFolder.id, AppStrings.allFolderId);
      expect(allFolder.name, AppStrings.allFoldersLabel);
      expect(allFolder.noteCount, 12);
      expect(allFolder.isPinned, isFalse);
    });

    test('buildFolderNameMap and findFolderById resolve folders cleanly', () {
      final DateTime now = DateTime(2026, 10, 10);
      final List<Folder> folders = <Folder>[
        Folder(
          id: 'f1',
          name: 'Work',
          isPinned: true,
          noteCount: 3,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      expect(FolderUtils.buildFolderNameMap(folders), <String, String>{
        'f1': 'Work',
      });
      expect(FolderUtils.findFolderById(folders, 'f1')?.name, 'Work');
      expect(FolderUtils.findFolderById(folders, 'missing'), isNull);
    });

    test(
      'validateName and isDuplicateName reject duplicates case-insensitively and exclude edited folder',
      () {
        final DateTime now = DateTime(2026, 10, 10);
        final List<Folder> folders = <Folder>[
          Folder(
            id: 'f1',
            name: 'Work',
            isPinned: false,
            noteCount: 0,
            createdAt: now,
            updatedAt: now,
          ),
          Folder(
            id: 'f2',
            name: 'Personal',
            isPinned: false,
            noteCount: 0,
            createdAt: now,
            updatedAt: now,
          ),
        ];

        expect(
          FolderUtils.validateName('   ', existingFolders: folders),
          AppStrings.folderNameRequiredError,
        );
        expect(
          FolderUtils.validateName('Work', existingFolders: folders),
          AppStrings.folderNameDuplicateError,
        );
        expect(
          FolderUtils.validateName('  work  ', existingFolders: folders),
          AppStrings.folderNameDuplicateError,
        );
        expect(
          FolderUtils.validateName('all', existingFolders: folders),
          AppStrings.folderNameDuplicateError,
        );
        expect(
          FolderUtils.validateName(
            'WORK',
            existingFolders: folders,
            excludeFolderId: 'f1',
          ),
          isNull,
        );
        expect(
          FolderUtils.validateName(
            'personal',
            existingFolders: folders,
            excludeFolderId: 'f1',
          ),
          AppStrings.folderNameDuplicateError,
        );
        expect(
          FolderUtils.validateName('Travel', existingFolders: folders),
          isNull,
        );
      },
    );
  });

  group('AddReminderBloc', () {
    test(
      'validates empty title and invalid end datetime before submitting',
      () async {
        final AddReminderBloc bloc = AddReminderBloc(
          initialDate: DateTime(2026, 10, 15),
        );
        addTearDown(bloc.close);

        bloc.add(const ReminderSubmitted());
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.titleError, AppStrings.reminderTitleRequiredError);
        expect(bloc.state.submittedReminder, isNull);

        bloc.add(const ReminderTitleChanged('Doctor Visit'));
        bloc.add(
          ReminderEndDateTimeChanged(
            bloc.state.startDateTime.subtract(const Duration(hours: 1)),
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.titleError, isNull);
        expect(
          bloc.state.dateTimeError,
          AppStrings.reminderEndBeforeStartError,
        );

        bloc.add(const ReminderAllDayToggled(true));
        bloc.add(const ReminderSubmitted());
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.submittedReminder, isNotNull);
        expect(bloc.state.submittedReminder!.title, 'Doctor Visit');
        expect(bloc.state.submittedReminder!.isAllDay, isTrue);
        expect(bloc.state.submittedReminder!.date, DateTime(2026, 10, 15));
      },
    );
  });
}
