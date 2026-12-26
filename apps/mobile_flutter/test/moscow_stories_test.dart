@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:langquest_mobile/core/backend/speech_check.dart';
import 'package:langquest_mobile/features/games/moscow/errands.dart';
import 'package:langquest_mobile/features/games/moscow/neighborhood.dart';

/// The 360 missions of Balade à Moscou, read the way a player meets them:
/// what is asked, what is done about it, and what is answered.
void main() {
  final voices = jsonDecode(File('../api/moscow-pilot/city.json').readAsStringSync()) as Map<String, dynamic>;
  final audio = voices['audio'] as Map<String, dynamic>;
  String voiceOf(Neighbor n) => (voices['roles'] as Map<String, dynamic>)[n.name][2] as String;
  // Whoever answers in the player's place in a recording.
  const learner = 'Puck';

  /// Every Russian line of [a] that is read aloud, and who says it.
  Iterable<(Line, String)> spoken(Adventure a) sync* {
    final voice = voiceOf(a.who);
    yield (a.cue, voice);
    if (a.back case final line?) yield (line, voice);
    yield (a.reaction, voice);
    yield (a.say, learner);
    if (a.errand case Errand(:final who?, :final line?)) yield (line, voiceOf(who));
  }

  void check(String what, Iterable<String> wrong) => expect(wrong, isEmpty, reason: what);

  test('every story says who needs what, and asks one thing at a time', () {
    expect(adventures, hasLength(360));
    check('no reason to help', [
      for (final a in adventures)
        if (a.need.length < 25 || a.need.length > 190) '${a.id}: ${a.need}',
    ]);
    check('the question has no answer, or two', [
      for (final a in adventures)
        if (a.ask.isEmpty || a.right.isEmpty || a.wrong.isEmpty || a.right == a.wrong) '${a.id}: ${a.ask}',
    ]);
    // Two answers of very different lengths give the good one away, and a
    // long one does not fit a button.
    check('an answer too long for its button', [
      for (final a in adventures)
        if (a.right.length > 62 || a.wrong.length > 62) '${a.id}: ${a.right} / ${a.wrong}',
    ]);
    // The question used to come under the French translation of its answer.
    check('the premise already answers the question', [
      for (final a in adventures)
        if (a.need.toLowerCase().contains(a.right.toLowerCase())) '${a.id}: ${a.right}',
    ]);
  });

  test('the player answers in their own words, never the resident’s', () {
    String bare(Line line) => spokenWords(line.ru);
    check('the resident’s line said back to them', [
      for (final a in adventures)
        if ([a.cue, ?a.back, a.reaction, ?a.errand?.line].any((l) => bare(l) == bare(a.say))) '${a.id}: ${a.say.ru}',
    ]);
    expect({for (final a in adventures) bare(a.say)}, hasLength(360));
    check('a reaction that repeats the question', [
      for (final a in adventures)
        if (bare(a.reaction) == bare(a.back ?? a.cue)) '${a.id}: ${a.reaction.ru}',
    ]);
  });

  test('an errand is about something: it shows, it has a result and somebody asks about it', () {
    check('an errand without a result', [
      for (final a in adventures)
        if (a.errand case final e? when e.label.isEmpty || e.done.length < 15 || e.done.length > 125) '${a.id}: ${e.done}',
    ]);
    check('a label too long for the button', [
      for (final a in adventures)
        if (a.errand case final e? when e.label.length > 34) '${a.id}: ${e.label}',
    ]);
    check('nobody asks what came of it', [
      for (final a in adventures)
        if ((a.errand == null) != (a.back == null)) '${a.id}: ${a.title}',
    ]);
    for (final a in adventures) {
      final e = a.errand;
      if (e == null) continue;
      switch (e.task) {
        case Task.take:
          expect(e.thing, isNotNull, reason: '${a.id} picks up nothing');
        case Task.read:
          expect(e.sign, matches(RegExp('[А-ЯЁ]{2}')), reason: '${a.id} has nothing to read');
        case Task.ask:
          expect(e.who, isNot(a.who), reason: '${a.id} sends the player to the resident who sent them');
          expect(e.who!.district, a.zone, reason: '${a.id} sends the player to another district');
        case Task.act || Task.follow:
          break;
      }
      expect(e.at == null, e.task == Task.ask, reason: '${a.id} is nowhere');
      expect(errandIcon(e), isNotNull);
    }
    // Most first missions get the player walking.
    expect(adventures.where((a) => a.band == 0 && a.errand != null).length, greaterThan(40));
  });

  test('a puzzle can be solved from what it shows', () {
    final puzzles = [
      for (final a in adventures)
        if (a.puzzle case final p?) (a, p),
    ];
    expect(puzzles, isNotEmpty);
    for (final (a, p) in puzzles) {
      expect(p.choices.length, greaterThan(1), reason: '${a.id}');
      expect(p.choices.toSet(), hasLength(p.choices.length), reason: '${a.id}');
      expect(p.steps.every((s) => s.$1.isNotEmpty && s.$2 >= 0 && s.$2 < p.choices.length), isTrue, reason: '${a.id}');
      // A mistake opens the hint.
      expect(p.free || p.help.isNotEmpty, isTrue, reason: '${a.id}');
      // Not the same button every time, which is what a rhythm « pause,
      // pause, pause » came down to.
      if (p.steps.length > 2) expect({for (final s in p.steps) s.$2}.length, greaterThan(1), reason: '${a.id}');
    }
  });

  test('the series go on from what they established', () {
    for (var arc = 0; arc < arcs.length; arc++) {
      final episodes = adventures.where((a) => a.arc == arc).toList()..sort((a, b) => a.episode - b.episode);
      expect([for (final a in episodes) a.episode], [for (var i = 1; i <= episodes.length; i++) i], reason: arcs[arc]);
      for (final (i, a) in episodes.indexed) {
        expect(a.previous, i == 0 ? isNull : episodes[i - 1]);
        expect(a.after, isNotEmpty, reason: '${a.id} establishes nothing in « ${arcs[arc]} »');
        if (i > 0) expect(a.band, greaterThanOrEqualTo(episodes[i - 1].band), reason: '${a.id}');
      }
    }
  });

  test('Russian lines are read aloud as written, each in the voice of whoever says it', () {
    final faults = <String>[], lines = <String, String>{};
    for (final a in adventures) {
      for (final (line, voice) in spoken(a)) {
        if (line.fr.isEmpty) faults.add('${a.id}: ${line.ru} has no translation');
        // Read aloud, a figure can be said several ways, and a Latin letter
        // looks like a Russian one.
        if (RegExp('[A-Za-z0-9]').hasMatch(line.ru)) faults.add('${a.id}: ${line.ru} mixes in Latin letters or figures');
        final before = lines.putIfAbsent(line.ru, () => voice);
        if (before != voice) faults.add('${a.id}: ${line.ru} is said by two voices');
        if (audio[line.ru] != voice) faults.add('${a.id}: city.json needs ${jsonEncode(line.ru)}: ${jsonEncode(voice)}');
      }
    }
    expect(faults, isEmpty);
  });

  test('every object has a model in the 3D scene', () {
    final scene = File('tool/moscow/things.js').readAsStringSync(), bundle = File('web/moscow-scene.js').readAsStringSync();
    for (final thing in Thing.values) {
      expect(scene, contains('  ${thing.name}(s) {'), reason: 'things.js draws no ${thing.name}');
      expect(bundle, contains(RegExp('[{,]${thing.name}\\(')), reason: 'the bundle was built without ${thing.name}: see tool/moscow/README.md');
      expect(adventures.any((a) => a.errand?.thing == thing), isTrue, reason: '${thing.name} is used by no story');
    }
  });

  test('a save keeps its place when a story has no errand', () {
    for (final a in adventures) {
      expect(a.plan(), hasLength(a.steps));
      expect(a.stage(0), 0);
      expect(a.stage(2), a.steps - 1);
      expect(a.stage(3), a.steps);
      // A save made when every story had an errand.
      expect(a.stage(1), 1);
      expect(a.partner(0), a.who);
      expect(a.partner(2), a.who);
      expect(a.partner(1), a.errand == null ? a.who : a.errand!.who);
    }
  });
}
