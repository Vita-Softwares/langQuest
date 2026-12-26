@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:langquest_mobile/core/services/learner_store.dart';
import 'package:langquest_mobile/core/theme/accents.dart';
import 'package:langquest_mobile/core/theme/app_theme.dart';
import 'package:langquest_mobile/core/theme/colors.dart';
import 'package:langquest_mobile/features/games/moscow/city_book.dart';
import 'package:langquest_mobile/features/games/moscow/city_controls.dart';
import 'package:langquest_mobile/features/games/moscow/dialogue.dart';
import 'package:langquest_mobile/features/games/moscow/mission_talk.dart';
import 'package:langquest_mobile/features/games/moscow/neighborhood.dart';
import 'package:langquest_mobile/features/games/moscow/phrase_builder.dart';
import 'package:langquest_mobile/features/games/moscow/preferences.dart';

import 'moscow_test.dart' show russian;
import 'support.dart';

/// The 360 missions, each played from its first line to its last the way a
/// player does it: by touching what is on the screen.
void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    // With the real letters. The ones tests use by default are far wider.
    for (final (family, files) in const [
      ('Inter', ['Inter-Regular', 'Inter-Medium', 'Inter-SemiBold', 'Inter-Bold']),
      ('Outfit_700', ['Outfit-Bold']),
      ('Outfit_600', ['Outfit-SemiBold']),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$file.ttf').readAsBytesSync())));
      }
      await loader.load();
    }
    // A button outside the screen, or under something else, cannot be used.
    WidgetController.hitTestWarningShouldBeFatal = true;
  });
  tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

  Future<void> tell(WidgetTester t, Size phone, int level, Iterable<Adventure> stories) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = phone;
    addTearDown(t.view.reset);
    final app = ProviderContainer(overrides: await testOverrides(device: 'fr', adventure: true));
    addTearDown(app.dispose);
    final prefs = CitySettings();
    final theme = buildAppTheme(LangQuestColors.light, CourseAccent.forTrack(null), isDark: false);
    Finder choice(String words) => find.widgetWithText(SoftChoice, cityLabel(prefs.script, words));
    Future<void> touch(Finder button, {bool scroll = false}) async {
      if (scroll) await t.ensureVisible(button);
      await t.tap(button);
      await t.pump();
    }

    for (final a in stories) {
      final book = CityBook(app.read(learnerStoreProvider))
        ..active = a
        ..step = 0;
      final world = Neighborhood()..reduced = true;
      world.visit(a.zone, visitor: a.who.district == a.zone ? null : a.who);
      final said = <String?>[];
      var told = false;
      Future<void> meet(Neighbor who) async {
        world.converse(who);
        await t.pumpWidget(
          UncontrolledProviderScope(
            container: app,
            child: MaterialApp(
              theme: theme,
              home: Scaffold(
                body: StatefulBuilder(
                  builder: (context, set) => MissionTalk(
                    key: ValueKey((a.id, who)),
                    story: a,
                    person: who,
                    book: book,
                    world: world,
                    prefs: prefs,
                    level: level,
                    course: russian,
                    player: null,
                    changed: () => set(() {}),
                    leave: ([words]) => said.add(words),
                    close: () => told = true,
                  ),
                ),
              ),
            ),
          ),
        );
        await t.pump();
      }

      final where = '${a.id} ${a.title}';
      await meet(a.who);
      await touch(choice(a.right));
      if (a.errand case final errand?) {
        expect(find.text(errand.label), findsOneWidget, reason: where);
        await touch(find.byType(PrimaryAction));
        expect(said, [null], reason: where);
        if (errand.who case final other?) {
          await meet(other);
          await touch(find.byType(PrimaryAction));
          expect(said.last, errand.done, reason: where);
        } else {
          book.advance();
        }
        await meet(a.who);
      }
      if (a.puzzle case final puzzle?) {
        for (final (_, i) in puzzle.free ? const [('', 0)] : puzzle.steps) {
          await touch(find.byType(SoftChoice).at(i), scroll: true);
        }
      }
      final words = missionWords(a.say.ru);
      if (level == 1) {
        for (final word in words) {
          await touch(choice(word).first);
        }
      } else {
        // The same word may come twice in a sentence: one tile for each.
        final length = (words.length / 7).ceil().clamp(1, 20);
        for (var i = 0; i < words.length; i += length) {
          final piece = cityLabel(prefs.script, words.skip(i).take(length).join(' '));
          final tile = find.ancestor(of: find.text(piece), matching: find.byWidgetPredicate((w) => w is OutlinedButton && w.onPressed != null));
          await touch(tile.first, scroll: true);
        }
        await touch(find.text('Valider'), scroll: true);
      }
      expect(book.step, 3, reason: where);
      expect(told, isFalse, reason: where);
      await touch(find.byType(PrimaryAction));
      expect(told, isTrue, reason: where);
      expect(t.takeException(), isNull, reason: where);
      await t.pumpWidget(const SizedBox());
      world.dispose();
    }
  }

  // The size a small iPhone leaves to a page under its address bar.
  testWidgets('every mission is told to its end, one word at a time, with its buttons in sight on a small phone', (t) async {
    await tell(t, const Size(375, 548), 1, adventures);
  });

  testWidgets('an answer comes together from its words in disorder, on any level of the missions', (t) async {
    await tell(t, const Size(360, 640), 3, adventures.where((a) => a.id % 5 == 0));
  });
}
