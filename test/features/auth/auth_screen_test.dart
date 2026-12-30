import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

class _State extends ChangeNotifier implements AppState {
  @override
  ThemeMode themeMode = ThemeMode.system;

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Auth extends ChangeNotifier implements AuthController {
  AuthErrorKind? answer;
  int asked = 0;

  @override
  bool isBusy = false;

  void work() {
    isBusy = true;
    notifyListeners();
  }

  @override
  Future<AuthErrorKind?> signInWithGoogle() async {
    asked++;
    return answer;
  }

  final reviewers = <(String, String)>[];

  @override
  bool allowsReviewer = false;

  @override
  Future<AuthErrorKind?> signInAsReviewer(String email, String password) async {
    reviewers.add((email, password));
    return answer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _State state;
  late _Auth auth;

  Future<void> open(WidgetTester tester, {bool allowsReviewer = false}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    state = _State();
    auth = _Auth()..allowsReviewer = allowsReviewer;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppState>.value(value: state),
          ChangeNotifierProvider<AuthController>.value(value: auth),
        ],
        child: Consumer<AppState>(
          builder: (_, state, _) => MaterialApp(
            theme: NumerTheme.build(
              seed: const Color(0xFF2F46FF),
              brightness: Brightness.light,
            ),
            darkTheme: NumerTheme.build(
              seed: const Color(0xFF2F46FF),
              brightness: Brightness.dark,
            ),
            themeMode: state.themeMode,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AuthScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('google is the only way in', (tester) async {
    await open(tester);

    expect(find.byType(TextField), findsNothing);
    expect(find.byType(FilledButton), findsOneWidget);
    await tester.tap(find.text('Continue with Google'));
    expect(auth.asked, 1);

    auth.work();
    await tester.pump();
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('another account is told which one to choose', (tester) async {
    await open(tester);
    auth.answer = AuthErrorKind.universityOnly;
    await tester.tap(find.text('Continue with Google'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Choose your @nu.edu.kz account.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('holding the hint opens the way in of app review', (
    tester,
  ) async {
    await open(tester);
    await tester.longPress(find.text('Only @nu.edu.kz email'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);

    await open(tester, allowsReviewer: true);

    await tester.longPress(find.text('Only @nu.edu.kz email'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'review@example.com');
    await tester.enterText(find.byType(TextField).last, 'secret');
    await tester.pump();

    auth.answer = AuthErrorKind.signInFailed;
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Could not sign in. Try again.'), findsOneWidget);

    auth.answer = null;
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(auth.reviewers, hasLength(2));
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('the theme starts as the phone and has two sides', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    await tester.tap(find.bySemanticsLabel('Appearance, Light'));
    await tester.pumpAndSettle();
    expect(state.themeMode, ThemeMode.dark);
    await tester.tap(find.bySemanticsLabel('Appearance, Dark'));
    await tester.pumpAndSettle();
    expect(state.themeMode, ThemeMode.light);
    expect(find.bySemanticsLabel('Language, English'), findsOneWidget);
    semantics.dispose();
  });
}
