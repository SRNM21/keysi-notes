import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/theme/app_theme.dart';
import 'package:keysi_notes/core/utils/messenger.dart';
import 'package:keysi_notes/features/shared/bloc/back_to_exit_cubit.dart';
import 'package:keysi_notes/features/shared/views/layouts/back_to_exit_scope.dart';

void main() {
  group('BackToExitCubit', () {
    test('arms exit and automatically resets after resetDuration', () async {
      final BackToExitCubit cubit = BackToExitCubit(
        resetDuration: const Duration(milliseconds: 50),
      );
      addTearDown(cubit.close);

      expect(cubit.state, isFalse);

      cubit.armExit();
      expect(cubit.state, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(cubit.state, isFalse);
    });

    test('reset immediately clears armed state', () {
      final BackToExitCubit cubit = BackToExitCubit();
      addTearDown(cubit.close);

      cubit.armExit();
      expect(cubit.state, isTrue);

      cubit.reset();
      expect(cubit.state, isFalse);
    });
  });

  group('BackToExitScope', () {
    late int systemPopCount;

    setUp(() {
      systemPopCount = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (
            MethodCall call,
          ) async {
            if (call.method == 'SystemNavigator.pop') {
              systemPopCount += 1;
            }
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    GoRouter createTestRouter() {
      return GoRouter(
        initialLocation: '/',
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (BuildContext context, GoRouterState state) {
              return BackToExitScope(
                child: Scaffold(
                  drawer: const Drawer(child: Text('Drawer Content')),
                  body: Column(
                    children: <Widget>[
                      const Text('Root Screen'),
                      TextButton(
                        onPressed: () => context.push('/details'),
                        child: const Text('Push Details'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          GoRoute(
            path: '/details',
            builder: (BuildContext context, GoRouterState state) {
              return const BackToExitScope(
                child: Scaffold(body: Text('Details Screen')),
              );
            },
          ),
        ],
      );
    }

    testWidgets(
      'first back press on last route shows snackbar and second press exits',
      (WidgetTester tester) async {
        final GoRouter router = createTestRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MaterialApp.router(
            scaffoldMessengerKey: Messenger.scaffoldMessengerKey,
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        );
        await tester.pumpAndSettle();

        await tester.binding.handlePopRoute();
        await tester.pump();

        expect(systemPopCount, 0);
        expect(
          find.text(AppStrings.pressBackAgainToExitMessage),
          findsOneWidget,
        );

        await tester.binding.handlePopRoute();
        await tester.pump();

        expect(systemPopCount, 1);

        await tester.pump(AppDimensions.backToExitDuration);
      },
    );

    testWidgets(
      'resets exit confirmation after timeout so next back press prompts again',
      (WidgetTester tester) async {
        final GoRouter router = createTestRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MaterialApp.router(
            scaffoldMessengerKey: Messenger.scaffoldMessengerKey,
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        );
        await tester.pumpAndSettle();

        await tester.binding.handlePopRoute();
        await tester.pump();
        expect(systemPopCount, 0);
        expect(
          find.text(AppStrings.pressBackAgainToExitMessage),
          findsOneWidget,
        );

        await tester.pump(
          AppDimensions.backToExitDuration + const Duration(milliseconds: 200),
        );
        await tester.pumpAndSettle();

        await tester.binding.handlePopRoute();
        await tester.pump();

        expect(systemPopCount, 0);
        expect(
          find.text(AppStrings.pressBackAgainToExitMessage),
          findsOneWidget,
        );

        await tester.pump(AppDimensions.backToExitDuration);
      },
    );

    testWidgets('pops pushed route normally without showing exit prompt', (
      WidgetTester tester,
    ) async {
      final GoRouter router = createTestRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          scaffoldMessengerKey: Messenger.scaffoldMessengerKey,
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Push Details'));
      await tester.pumpAndSettle();
      expect(find.text('Details Screen'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(systemPopCount, 0);
      expect(find.text('Root Screen'), findsOneWidget);
      expect(find.text(AppStrings.pressBackAgainToExitMessage), findsNothing);
    });

    testWidgets(
      'closes open drawer on back press without showing exit prompt',
      (WidgetTester tester) async {
        final GoRouter router = createTestRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MaterialApp.router(
            scaffoldMessengerKey: Messenger.scaffoldMessengerKey,
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        );
        await tester.pumpAndSettle();

        final ScaffoldState scaffoldState = tester.state<ScaffoldState>(
          find.byType(Scaffold),
        );
        scaffoldState.openDrawer();
        await tester.pumpAndSettle();
        expect(find.text('Drawer Content'), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(systemPopCount, 0);
        expect(scaffoldState.isDrawerOpen, isFalse);
        expect(find.text(AppStrings.pressBackAgainToExitMessage), findsNothing);
      },
    );
  });
}
