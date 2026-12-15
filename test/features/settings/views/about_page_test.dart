import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/app/package_app_info_service.dart';
import 'package:keysi_notes/core/config/config.dart';
import 'package:keysi_notes/core/contracts/app_info_service.dart';
import 'package:keysi_notes/core/theme/app_colors.dart';
import 'package:keysi_notes/core/theme/app_theme.dart';
import 'package:keysi_notes/core/utils/messenger.dart';
import 'package:keysi_notes/features/settings/views/components/about_artwork.dart';
import 'package:keysi_notes/features/settings/views/components/about_footer_meta.dart';
import 'package:keysi_notes/features/settings/views/components/about_message.dart';
import 'package:keysi_notes/features/settings/views/components/about_sign_off.dart';
import 'package:keysi_notes/features/settings/views/pages/about_page.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:package_info_plus/package_info_plus.dart';

class _FakeAppInfoService implements AppInfoService {
  final AppVersionInfo _info;

  const _FakeAppInfoService(this._info);

  @override
  AppVersionInfo? get cachedVersionInfo => _info;

  @override
  Future<AppVersionInfo> getVersionInfo() async => _info;
}

String _resolveAssetName(Image image) {
  final ImageProvider<Object> provider = image.image;
  if (provider is ResizeImage) {
    return (provider.imageProvider as AssetImage).assetName;
  }
  return (provider as AssetImage).assetName;
}

void main() {
  const AppVersionInfo testVersion = AppVersionInfo(
    version: '1.0.0',
    buildNumber: '1',
  );
  const String expectedFullVersion = 'Version 1.0.0 (1)';

  group('AboutPage', () {
    testWidgets(
      'renders on white background without cards in column order with portfolio and real version last',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const AboutPage(
              appInfoService: _FakeAppInfoService(testVersion),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Scaffold scaffold = tester.widget<Scaffold>(
          find.byType(Scaffold),
        );
        expect(scaffold.backgroundColor, equals(AppColors.white));
        expect(find.byType(KeysiCard), findsNothing);
        expect(find.byType(Card), findsNothing);

        expect(find.text(AppStrings.aboutHeaderTitle), findsOneWidget);
        expect(find.text(AppStrings.aboutMessageParagraph), findsOneWidget);
        expect(find.text(AppStrings.aboutSignOffMessage), findsOneWidget);
        expect(find.text(AppStrings.aboutSignOffMessageBy), findsOneWidget);
        expect(find.text(AppStrings.aboutPortfolioUrl), findsOneWidget);
        expect(find.text(expectedFullVersion), findsOneWidget);

        expect(
          AppStrings.aboutMessageParagraph,
          allOf(
            contains('Greg'),
            contains('Kath (Keysi)'),
            contains('notes, events, and lists'),
            isNot(contains(AppStrings.aboutPortfolioUrl)),
          ),
        );

        final List<Image> images = tester
            .widgetList<Image>(find.byType(Image))
            .toList();
        expect(images, hasLength(2));
        expect(_resolveAssetName(images[0]), equals(AppAssets.mofuAbout1));
        expect(_resolveAssetName(images[1]), equals(AppAssets.mofuAbout2));

        final Finder artworks = find.byType(AboutArtwork);
        final Offset heroTop = tester.getTopLeft(artworks.first);
        final Offset messageTop = tester.getTopLeft(find.byType(AboutMessage));
        final Offset footerImageTop = tester.getTopLeft(artworks.last);
        final Offset signOffTop = tester.getTopLeft(find.byType(AboutSignOff));
        final Offset footerMetaTop = tester.getTopLeft(
          find.byType(AboutFooterMeta),
        );

        expect(heroTop.dy, lessThan(messageTop.dy));
        expect(messageTop.dy, lessThan(footerImageTop.dy));
        expect(footerImageTop.dy, lessThan(signOffTop.dy));
        expect(signOffTop.dy, lessThan(footerMetaTop.dy));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'loads real runtime version asynchronously via PackageAppInfoService',
      (WidgetTester tester) async {
        final AppInfoService service = PackageAppInfoService(
          loader: () async => PackageInfo(
            appName: AppStrings.appTitle,
            packageName: 'com.greg.keysi_notes',
            version: '1.0.0',
            buildNumber: '42',
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: AboutPage(appInfoService: service),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Version 1.0.0 (42)'), findsOneWidget);
        expect(service.cachedVersionInfo?.version, equals('1.0.0'));
        expect(service.cachedVersionInfo?.buildNumber, equals('42'));
      },
    );

    testWidgets(
      'adapts background, text colors, and system overlay style when app is in dark mode',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const AboutPage(
              appInfoService: _FakeAppInfoService(testVersion),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Scaffold scaffold = tester.widget<Scaffold>(
          find.byType(Scaffold),
        );
        expect(scaffold.backgroundColor, equals(AppColors.darkPlumSurface));

        final AnnotatedRegion<SystemUiOverlayStyle> overlayRegion = tester
            .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
              find.byType(AnnotatedRegion<SystemUiOverlayStyle>).last,
            );
        expect(
          overlayRegion.value.statusBarIconBrightness,
          equals(Brightness.light),
        );
        expect(
          overlayRegion.value.systemNavigationBarIconBrightness,
          equals(Brightness.light),
        );
        expect(
          overlayRegion.value.systemNavigationBarColor,
          equals(AppColors.darkPlumSurface),
        );

        final Text titleText = tester.widget<Text>(
          find.text(AppStrings.appTitle),
        );
        expect(titleText.style?.color, equals(AppColors.kawaiiPink));

        final Text messageText = tester.widget<Text>(
          find.text(AppStrings.aboutMessageParagraph),
        );
        expect(messageText.style?.color, equals(AppColors.darkRoseInk));

        await tester.scrollUntilVisible(find.text(expectedFullVersion), 200);

        final Text signOffText = tester.widget<Text>(
          find.text(AppStrings.aboutSignOffMessage),
        );
        expect(signOffText.style?.color, equals(AppColors.kawaiiPink));

        final Text signOffByText = tester.widget<Text>(
          find.text(AppStrings.aboutSignOffMessageBy),
        );
        expect(signOffByText.style?.color, equals(AppColors.darkMutedRose));

        final Text portfolioText = tester.widget<Text>(
          find.text(AppStrings.aboutPortfolioUrl),
        );
        expect(portfolioText.style?.color, equals(AppColors.kawaiiPink));

        final Text versionText = tester.widget<Text>(
          find.text(expectedFullVersion),
        );
        expect(versionText.style?.color, equals(AppColors.darkMutedRose));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'back button navigates to settings route when opened directly',
      (WidgetTester tester) async {
        final GoRouter router = GoRouter(
          initialLocation: AppRoutes.settingsAbout,
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.settings,
              builder: (BuildContext context, GoRouterState state) =>
                  const Scaffold(body: Text('Settings Target')),
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.settingsAboutRelative,
                  builder: (BuildContext context, GoRouterState state) =>
                      const AboutPage(
                        appInfoService: _FakeAppInfoService(testVersion),
                      ),
                ),
              ],
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AboutPage), findsOneWidget);

        await tester.tap(find.byTooltip(AppStrings.backTooltip));
        await tester.pumpAndSettle();

        expect(find.text('Settings Target'), findsOneWidget);
        expect(find.byType(AboutPage), findsNothing);
      },
    );

    testWidgets(
      'tapping portfolio link launches https portfolio URL in browser',
      (WidgetTester tester) async {
        Uri? launchedUri;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: AboutPage(
              appInfoService: const _FakeAppInfoService(testVersion),
              urlLauncher: (Uri uri) async {
                launchedUri = uri;
                return true;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Finder portfolioButton = find.byKey(
          const ValueKey<String>(AppStrings.aboutPortfolioButtonKey),
        );
        await tester.scrollUntilVisible(portfolioButton, 200);
        await tester.tap(portfolioButton);
        await tester.pumpAndSettle();

        expect(launchedUri, equals(Uri.parse(AppStrings.aboutPortfolioHref)));
      },
    );

    testWidgets('shows error snackbar if opening portfolio link fails', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: Messenger.scaffoldMessengerKey,
          theme: AppTheme.lightTheme,
          home: AboutPage(
            appInfoService: const _FakeAppInfoService(testVersion),
            urlLauncher: (Uri uri) async => false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder portfolioButton = find.byKey(
        const ValueKey<String>(AppStrings.aboutPortfolioButtonKey),
      );
      await tester.scrollUntilVisible(portfolioButton, 200);
      await tester.tap(portfolioButton);
      await tester.pumpAndSettle();

      expect(
        find.text(AppStrings.aboutPortfolioLaunchErrorMessage),
        findsOneWidget,
      );
    });
  });
}
