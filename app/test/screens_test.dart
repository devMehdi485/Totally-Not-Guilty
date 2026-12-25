// Chaque écran, dans les deux langues, sur sept tailles d'écran : aucun texte ne doit déborder.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totally_not_guilty/core/app.dart';
import 'package:totally_not_guilty/core/session.dart';
import 'package:totally_not_guilty/main.dart';
import 'package:totally_not_guilty/screens/cases.dart';
import 'package:totally_not_guilty/screens/home.dart';
import 'package:totally_not_guilty/screens/onboarding.dart';
import 'package:totally_not_guilty/screens/play.dart';
import 'package:totally_not_guilty/screens/results.dart';
import 'package:totally_not_guilty/screens/settings.dart';
import 'package:totally_not_guilty/screens/shop.dart';
import 'package:totally_not_guilty/screens/streamer.dart';
import 'package:totally_not_guilty/screens/trial.dart';
import 'package:totally_not_guilty/ui/kit.dart' show BigScreen;

import 'brand_sheet_test.dart' show loadFonts;
import 'fake_server.dart';

const sizes = {
  'petit téléphone': Size(320, 568),
  'téléphone': Size(390, 844),
  'téléphone couché': Size(844, 390),
  'tablette': Size(800, 1280),
  'petit portable': Size(1280, 640),
  'PC': Size(1920, 1080),
  'ultra-large': Size(3440, 1440),
};

void main() {
  setUpAll(loadFonts);

  Future<void> show(WidgetTester t, Size size, Widget page, {double text = 1}) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(text)),
          child: BigScreen(child: child!),
        ),
        home: page,
      ),
    );
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 20));
  }

  for (final lang in ['fr', 'en']) {
    for (final MapEntry(key: name, value: size) in sizes.entries) {
      for (final streamer in [if (size.width > 1500) true, false]) {
        testWidgets('$lang, $name${streamer ? ', streamer' : ''}', (t) async {
          await t.runAsync(() => bootApp(lang: lang, prefs: {'streamer': streamer}));
          late Session s;
          Future<void> start({bool searched = true}) => t.runAsync(() async {
            s = await Session.start(caseId: 'pop');
            if (searched) {
              await s.search('balloon');
              await s.seat('kipik');
            }
          }).then((_) {});

          for (final page in [const HomeScreen(), const OnboardingScreen(), const CasesScreen(), const ShopScreen(), const SettingsScreen(), const SettingsScreen(section: 'account')]) {
            await show(t, size, page);
          }
          await show(t, size, Scaffold(body: SingleChildScrollView(child: CaseSheet(app.catalog!.cases.first))));
          await show(t, size, Scaffold(body: SingleChildScrollView(child: CaseSheet(app.catalog!.cases.last))));
          await show(t, size, const Scaffold(body: SingleChildScrollView(child: AccountForm())));
          await start(searched: false);
          await show(t, size, FlashScreen(s));
          await start(searched: false);
          await show(t, size, PlayScreen(s));
          await start();
          await show(t, size, PlayScreen(s));
          await close(t);
          await start();
          final desk = StreamDesk(s);
          await show(t, size, TrialScreen(s, stream: desk));
          for (final next in [s.info.suspects.first.name, s.info.suspects.first.motives.first.name]) {
            await t.tap(find.textContaining(next).first, warnIfMissed: false);
            await t.pump(const Duration(milliseconds: 500));
            await t.pump(const Duration(milliseconds: 500));
          }
          expect(find.textContaining('INTUITION').evaluate().isNotEmpty || find.textContaining('GUT').evaluate().isNotEmpty, isTrue);
          await t.runAsync(() => s.accuse('rosa', 'x', null));
          await show(t, size, ResultsScreen(s, quote: 'Moi ? Jamais. Enfin… presque.'));
          await t.drag(find.byType(Scrollable).last, const Offset(0, -900), warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 400));
          await close(t);
        });
      }
    }
  }

  testWidgets('texte agrandi par le téléphone', (t) async {
    await t.runAsync(() => bootApp(prefs: {'bigText': true}));
    for (final page in [const HomeScreen(), const CasesScreen(), const SettingsScreen(), const ShopScreen(), const OnboardingScreen()]) {
      await show(t, const Size(360, 740), page, text: 1.3);
    }
    late Session s;
    await t.runAsync(() async {
      s = await Session.start(caseId: 'pop');
      await s.search('balloon');
      await s.seat('kipik');
    });
    await show(t, const Size(360, 740), PlayScreen(s), text: 1.3);
    await close(t);
  });

  testWidgets('serveur éteint : on peut réessayer', (t) async {
    late FakeServer server;
    await t.runAsync(() async => server = await bootApp(down: true));
    await t.pumpWidget(const TotallyNotGuilty());
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('Réessayer'), findsOneWidget);
    server.down = false;
    await t.runAsync(app.connect);
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(HomeScreen), findsOneWidget);
    await close(t);
  });

  testWidgets('créer un compte puis se déconnecter met le dossier à jour', (t) async {
    await t.runAsync(bootApp);
    await show(t, const Size(1280, 800), const SettingsScreen());
    Future<void> tap(String text) async {
      await t.tap(find.text(text).last);
      for (var i = 0; i < 5; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 300));
      }
    }

    expect(find.textContaining('Tu joues en invité'), findsOneWidget);
    await tap('Créer un compte');
    final form = find.descendant(of: find.byType(AccountForm), matching: find.byType(TextField));
    await t.enterText(form.at(0), 'ana@example.com');
    await t.enterText(form.at(1), 'motdepasse1');
    await tap('Créer mon compte');
    expect(find.byType(AccountForm), findsNothing);
    expect(find.text('ana@example.com'), findsOneWidget);
    app.update(() => app.streamer = true);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('ana@example.com'), findsNothing, reason: 'le mode streamer cache l’e-mail');
    await tap('Se déconnecter');
    expect(find.textContaining('Tu joues en invité'), findsOneWidget);
    await close(t);
  });

  test('les images de référence existent', () => expect(Directory('test/fixtures').listSync().length, greaterThan(8)));
}
