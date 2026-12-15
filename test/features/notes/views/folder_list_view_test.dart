import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/theme/app_theme.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/notes/views/components/folder_filter_chip.dart';
import 'package:keysi_notes/features/notes/views/layouts/folder_list_view.dart';
import 'package:keysi_notes/features/shared/views/components/notes_searchbar.dart';
import 'package:keysi_notes/features/shared/views/layouts/collapsible_search_list_layout.dart';

Folder _makeFolder(String id, String name) {
  final DateTime now = DateTime(2026, 12, 15);
  return Folder(
    id: id,
    name: name,
    isPinned: false,
    noteCount: 0,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('FolderListView', () {
    testWidgets(
      'starts at the left edge aligned with search bar when only All chip is shown',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: CollapsibleSearchListLayout(
                onSearchChanged: (_) {},
                belowSearchBar: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    FolderListView(
                      state: const FoldersLoaded(<Folder>[]),
                      selectedFolderId: null,
                      onFolderSelected: (_) {},
                    ),
                    const SizedBox(height: AppStyle.s3),
                  ],
                ),
                listBuilder: (_, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Offset searchBarTopLeft = tester.getTopLeft(
          find.byType(NotesSearchbar),
        );
        final Offset allChipTopLeft = tester.getTopLeft(
          find.byType(FolderFilterChip),
        );
        final Size folderListSize = tester.getSize(find.byType(FolderListView));

        expect(folderListSize.width, 375);
        expect(allChipTopLeft.dx, AppStyle.s5);
        expect(allChipTopLeft.dx, searchBarTopLeft.dx);
      },
    );

    testWidgets(
      'scrolls horizontally while clipping at viewport bounds and keeping symmetric end padding',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final List<Folder> folders = List<Folder>.generate(
          8,
          (int index) => _makeFolder('folder_$index', 'Folder Number $index'),
        );
        String? selectedId;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Column(
                children: <Widget>[
                  FolderListView(
                    state: FoldersLoaded(folders),
                    selectedFolderId: null,
                    onFolderSelected: (String? id) => selectedId = id,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final SingleChildScrollView scrollView = tester
            .widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
        expect(scrollView.clipBehavior, Clip.hardEdge);
        expect(scrollView.scrollDirection, Axis.horizontal);

        final Finder allChipFinder = find.ancestor(
          of: find.text(AppStrings.allFoldersLabel),
          matching: find.byType(FolderFilterChip),
        );
        final double initialLeft = tester.getTopLeft(allChipFinder).dx;
        expect(initialLeft, AppStyle.s5);

        final ScrollController controller = scrollView.controller!;
        expect(controller.position.maxScrollExtent, greaterThan(0));

        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pumpAndSettle();

        final double scrolledAllLeft = tester.getTopLeft(allChipFinder).dx;
        expect(scrolledAllLeft, lessThan(0));

        final Finder lastChipFinder = find.ancestor(
          of: find.text('Folder Number 7'),
          matching: find.byType(FolderFilterChip),
        );
        final double lastChipRight = tester.getTopRight(lastChipFinder).dx;
        expect(lastChipRight, closeTo(375 - AppStyle.s5, 0.01));

        await tester.tap(lastChipFinder);
        await tester.pump();
        expect(selectedId, 'folder_7');
      },
    );

    testWidgets(
      'renders cleanly in landscape safe area, dark theme, and large text scale without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(812, 375);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final List<Folder> folders = <Folder>[
          _makeFolder('f1', 'Personal'),
          _makeFolder('f2', 'Work Notes'),
        ];

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(812, 375),
                padding: EdgeInsets.symmetric(horizontal: 44),
                textScaler: TextScaler.linear(2),
                disableAnimations: true,
              ),
              child: Scaffold(
                body: SafeArea(
                  top: false,
                  child: Column(
                    children: <Widget>[
                      FolderListView(
                        state: FoldersLoaded(folders),
                        selectedFolderId: null,
                        onFolderSelected: (_) {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Finder allChipFinder = find.ancestor(
          of: find.text(AppStrings.allFoldersLabel),
          matching: find.byType(FolderFilterChip),
        );
        expect(tester.getTopLeft(allChipFinder).dx, 44 + AppStyle.s5);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
