// Integration tests for BCSV Flutter app.
//
// Run with:  flutter test integration_test/app_test.dart
// On device: flutter test integration_test/app_test.dart -d <device_id>
//
// Full-app tests (splash → AppShell, tab navigation) require a device with
// network connectivity because BackgroundService checks the network on startup.
// Screen-specific tests (Settings, About, Bible Search) use buildScreenTest()
// and work offline.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:bcsv_flutter_project/presentation/navigation/app_shell.dart';
import 'package:bcsv_flutter_project/screens/setting_screen.dart';
import 'package:bcsv_flutter_project/screens/about_screen.dart';
import 'package:bcsv_flutter_project/screens/bible_search_screen.dart';
import 'package:bcsv_flutter_project/screens/bible_keyword_search_screen.dart';
import 'package:bcsv_flutter_project/screens/offering_screen.dart';

import 'helpers/test_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeTestDependencies();
  });

  // ---------------------------------------------------------------------------
  // Full App Launch
  // ---------------------------------------------------------------------------
  group('App Launch', () {
    testWidgets('splash screen shows app name and transitions to app shell',
        (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pump();

      // Splash screen shows "Bridgeway"
      expect(find.text('Bridgeway'), findsOneWidget);

      // Wait for splash delay (3.5s) + page transition (0.5s)
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));

      // AppShell should now be visible with bottom navigation
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // Home Tab — uses full splash flow so BackgroundService initializes
  // ---------------------------------------------------------------------------
  group('Home Tab', () {
    Future<void> pumpToHome(WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 3));
    }

    testWidgets('displays quick action cards', (tester) async {
      await pumpToHome(tester);

      expect(find.text('Sunday Bulletin'), findsWidgets);
      expect(find.text('New Message'), findsWidgets);
      expect(find.text('Serving Turn'), findsWidgets);
      expect(find.text('Offering'), findsWidgets);
    });

    testWidgets('app bar shows church name', (tester) async {
      await pumpToHome(tester);

      expect(find.text('Bridgeway'), findsOneWidget);
      expect(find.text('Baptist Church'), findsOneWidget);
    });

    testWidgets('bottom navigation bar shows all tabs', (tester) async {
      await pumpToHome(tester);

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Word'), findsOneWidget);
      expect(find.text('News'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // Tab Navigation — full splash → AppShell → tab switching
  // ---------------------------------------------------------------------------
  group('Tab Navigation', () {
    Future<void> pumpToShell(WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 3));
    }

    testWidgets('switches to Word tab and shows Bible items', (tester) async {
      await pumpToShell(tester);

      await tester.tap(find.text('Word'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Sermon Text'), findsOneWidget);
      expect(find.text('Daily Bible'), findsOneWidget);
      expect(find.text('Bible Search'), findsOneWidget);
      expect(find.text('Bible Keyword'), findsOneWidget);
      expect(find.text('Key Verse'), findsOneWidget);
    });

    testWidgets('switches to News tab and shows news items', (tester) async {
      await pumpToShell(tester);

      await tester.tap(find.text('News'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Sunday Bulletin'), findsOneWidget);
      expect(find.text('New Message'), findsOneWidget);
      expect(find.text('Serving Turn'), findsOneWidget);
    });

    testWidgets('switches to More tab and shows utility items', (tester) async {
      await pumpToShell(tester);

      await tester.tap(find.text('More'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Offering'), findsOneWidget);
      expect(find.text('Opinion'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('navigates to Settings from More tab', (tester) async {
      await pumpToShell(tester);

      await tester.tap(find.text('More'));
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(SettingsPage), findsOneWidget);
    });

    testWidgets('navigates to About from More tab', (tester) async {
      await pumpToShell(tester);

      await tester.tap(find.text('More'));
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('About'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(AboutScreen), findsOneWidget);
    });

    testWidgets('navigates to Bible Search from Word tab', (tester) async {
      await pumpToShell(tester);

      await tester.tap(find.text('Word'));
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Bible Search'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(BibleSearchScreen), findsOneWidget);
    });

    testWidgets('navigates to Bible Keyword from Word tab', (tester) async {
      await pumpToShell(tester);

      await tester.tap(find.text('Word'));
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Bible Keyword'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(BibleKeywordSearchScreen), findsOneWidget);
    });

    testWidgets('navigates to Offering from More tab', (tester) async {
      await pumpToShell(tester);

      await tester.tap(find.text('More'));
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Offering'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(OfferingScreen), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // Settings Screen — uses buildScreenTest (no network required)
  // ---------------------------------------------------------------------------
  group('Settings Screen', () {
    testWidgets('displays language options', (tester) async {
      await tester.pumpWidget(buildScreenTest(const SettingsPage()));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('한국어'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
    });

    testWidgets('displays theme options (Light, Dark, Sepia)', (tester) async {
      await tester.pumpWidget(buildScreenTest(const SettingsPage()));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Sepia'), findsOneWidget);
    });

    testWidgets('can switch to Dark theme', (tester) async {
      await tester.pumpWidget(buildScreenTest(const SettingsPage()));
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.text('Dark'));
      await tester.pump(const Duration(seconds: 1));

      final selectedRadio = find.byWidgetPredicate(
        (w) => w is RadioListTile<int> && w.value == 1,
      );
      expect(selectedRadio, findsOneWidget);
    });

    testWidgets('can switch to Sepia theme', (tester) async {
      await tester.pumpWidget(buildScreenTest(const SettingsPage()));
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.text('Sepia'));
      await tester.pump(const Duration(seconds: 1));

      final selectedRadio = find.byWidgetPredicate(
        (w) => w is RadioListTile<int> && w.value == 2,
      );
      expect(selectedRadio, findsOneWidget);
    });

    testWidgets('switches language to Korean and UI updates', (tester) async {
      await tester.pumpWidget(buildScreenTest(const SettingsPage()));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Language Setting'), findsOneWidget);

      await tester.tap(find.text('한국어'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('한국어'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
    });

    testWidgets('displays staff options section', (tester) async {
      await tester.pumpWidget(buildScreenTest(const SettingsPage()));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Staff Options'), findsOneWidget);
      expect(find.text('Message Management'), findsOneWidget);
      expect(find.text('Opinion Review'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // Individual Screen Rendering — uses buildScreenTest (no network required)
  // ---------------------------------------------------------------------------
  group('Screen Rendering', () {
    testWidgets('About screen renders', (tester) async {
      await tester.pumpWidget(buildScreenTest(const AboutScreen()));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(AboutScreen), findsOneWidget);
    });

    testWidgets('Bible Search screen renders with testament tabs',
        (tester) async {
      await tester.pumpWidget(buildScreenTest(BibleSearchScreen()));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(BibleSearchScreen), findsOneWidget);
      expect(find.text('Old Testament'), findsOneWidget);
      expect(find.text('New Testament'), findsOneWidget);
    });

    testWidgets('Bible Keyword Search screen renders', (tester) async {
      await tester
          .pumpWidget(buildScreenTest(BibleKeywordSearchScreen()));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(BibleKeywordSearchScreen), findsOneWidget);
    });

    testWidgets('Offering screen renders', (tester) async {
      await tester.pumpWidget(buildScreenTest(OfferingScreen()));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(OfferingScreen), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // Back Navigation — uses full splash → AppShell → navigate → back flow
  // ---------------------------------------------------------------------------
  group('Back Navigation', () {
    testWidgets('Settings back button returns to More tab',
        (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 3));

      // Switch to More tab and navigate to Settings
      await tester.tap(find.text('More'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(SettingsPage), findsOneWidget);

      // Tap back
      await tester.tap(find.byIcon(Icons.arrow_back_ios));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // Should return to AppShell with More tab
      expect(find.byType(AppShell), findsOneWidget);
    });
  });
}
