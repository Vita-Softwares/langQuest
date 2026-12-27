import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/audio/clip_player.dart';
import '../../../core/audio/course_speech.dart';
import '../../../core/backend/server_voice.dart';
import '../../../core/content/content_bundle.dart';
import '../../../core/services/app_state.dart';
import '../../../core/theme/typography.dart';
import 'bubble.dart';
import 'city_book.dart';
import 'city_controls.dart';
import 'conversation.dart';
import 'dialogue.dart';
import 'errands.dart';
import 'neighborhood.dart';
import 'phrase_builder.dart';
import 'preferences.dart';

enum _Scene {
  /// The resident says what they need. The player shows they understood.
  listen,

  /// What that sends the player to do.
  errand,

  /// Another resident answers the question the errand was about.
  relay,

  /// Something to sort out together before answering.
  puzzle,

  /// The player answers.
  answer,

  /// What the resident makes of it.
  outcome,
}

/// A mission, face to face. The resident speaks, the player shows they
/// understood, and on their return gives an answer of their own. Where the
/// story stands is [CityBook.step], so it can be left and taken up anywhere.
class MissionTalk extends ConsumerStatefulWidget {
  const MissionTalk({
    super.key,
    required this.story,
    required this.person,
    required this.book,
    required this.world,
    required this.prefs,
    required this.level,
    required this.course,
    required this.player,
    required this.changed,
    required this.leave,
    required this.close,
    this.keyboard = false,
  });
  final Adventure story;

  /// Who is in front: the resident of the story, or the one its errand sends
  /// the player to.
  final Neighbor person;
  final CityBook book;
  final Neighborhood world;
  final CitySettings prefs;
  final int level;
  final Course course;
  final ClipPlayer? player;
  final bool keyboard;

  /// The story has moved on: the street follows.
  final VoidCallback changed;

  /// Back to the walk, with something to say there.
  final void Function([String? said]) leave;

  /// The story is told: what it gave comes next.
  final VoidCallback close;
  @override
  ConsumerState<MissionTalk> createState() => MissionTalkState();
}

class MissionTalkState extends ConsumerState<MissionTalk> implements CloseUp {
  static const _unheard = 'Audio indisponible. La phrase reste accessible par écrit.';
  static const _small = TextStyle(fontSize: 14, color: Color(0xff544e6b), height: 1.33);
  final conversation = GlobalKey<StreetConversationState>();
  final progress = ValueNotifier<double>(0);
  final keys = FocusNode(debugLabel: 'moscow-mission', skipTraversal: true);
  final picks = <int>[];
  StreamSubscription<double>? _meter, _timing;
  int _play = 0;
  bool talking = false, waiting = false, slow = false;

  /// The resident's line was cut short, or never started, behind a sheet.
  bool unheard = false;
  bool swap = false, translated = false, hint = false, solved = false, amiss = false;
  String? message;

  /// The answer said aloud, and what it answers. Null while it is written.
  (Phrase said, Phrase cue)? aloud;

  /// The words of the answer already given, in writing or aloud.
  int given = 0;

  Adventure get a => widget.story;
  CityBook get book => widget.book;
  _Scene get _scene => widget.person != a.who
      ? _Scene.relay
      : switch (book.step) {
          0 => _Scene.listen,
          1 => _Scene.errand,
          2 => a.puzzle != null && !solved ? _Scene.puzzle : _Scene.answer,
          _ => _Scene.outcome,
        };

  /// What the resident says.
  Line get line => switch (_scene) {
    _Scene.listen || _Scene.errand => a.cue,
    _Scene.relay => a.errand?.line ?? a.cue,
    _Scene.puzzle || _Scene.answer => a.back ?? a.cue,
    _Scene.outcome => a.reaction,
  };
  String _w(String s) => cityLabel(widget.prefs.script, s);

  @override
  void initState() {
    super.initState();
    _begin();
  }

  @override
  void didUpdateWidget(MissionTalk oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.story != widget.story || oldWidget.person != widget.person) {
      _silence();
      _begin();
    }
  }

  void _begin() {
    swap = math.Random().nextBool();
    picks.clear();
    hint = solved = amiss = false;
    message = null;
    aloud = null;
    given = 0;
    _reveal();
    _autoplaySoon();
    _listenToKeys();
  }

  // Enter presses the main button, as on the street. Only when there is one:
  // at other times the keyboard belongs to whoever types an answer.
  void _listenToKeys() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _next != null && ModalRoute.isCurrentOf(context) != false) keys.requestFocus();
  });

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final next = _next;
    if (next == null || !keys.hasPrimaryFocus || event is! KeyDownEvent || event.logicalKey != LogicalKeyboardKey.enter) return KeyEventResult.ignored;
    next.$3();
    return KeyEventResult.handled;
  }

  // After the frame: a conversation that has just been closed still stops
  // the voice they share when it goes.
  void _autoplaySoon() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _autoplay();
  });

  // The translation stays closed while understanding the line is the point.
  // After that it is there for whoever is starting out.
  void _reveal() => translated = switch (_scene) {
    _Scene.listen || _Scene.relay => false,
    _Scene.errand => true,
    _ => widget.level <= 2,
  };

  @override
  void dispose() {
    _silence();
    progress.dispose();
    keys.dispose();
    super.dispose();
  }

  void _silence() {
    _play++;
    _quiet();
    widget.player?.stop();
  }

  void _quiet() {
    unawaited(_meter?.cancel());
    unawaited(_timing?.cancel());
    _meter = _timing = null;
    widget.world
      ..talking = false
      ..voiceEnergy = 0;
    talking = waiting = slow = false;
  }

  @override
  bool openSettings() {
    if (conversation.currentState case final talk?) return talk.openSettings();
    final cut = talking || waiting;
    setState(_silence);
    unheard = unheard || cut;
    return true;
  }

  @override
  void resumePrompt({bool changed = true}) {
    if (conversation.currentState case final talk?) {
      talk.resumePrompt(changed: changed);
    } else if (changed || unheard) {
      _autoplay();
    }
  }

  void _autoplay() {
    if (!(widget.prefs.autoVoice ?? ref.read(appStateProvider).learner.readAloud)) return;
    unheard = ModalRoute.isCurrentOf(context) == false;
    if (!unheard) unawaited(_say(line, automatic: true));
  }

  /// Reads [said] aloud. Only the resident's own lines move their mouth. A
  /// line without a recording stays silent unless the player asked for it.
  Future<void> _say(Line said, {bool slowly = false, bool automatic = false}) async {
    _silence();
    final id = _play, player = widget.player, voice = ref.read(courseSpeechProvider);
    final resident = !identical(said, a.say);
    if (!automatic) prepareReplies(player);
    progress.value = 0;
    setState(() {
      waiting = resident && player != null && voice != null;
      slow = resident && slowly;
      if (message == _unheard) message = null;
    });
    if (resident && player != null) {
      _timing = player.progress.listen((p) {
        if (!mounted || id != _play) return;
        if (!talking) {
          setState(() {
            waiting = false;
            widget.world.talking = talking = true;
          });
        }
        progress.value = p.clamp(0, 1);
      });
      _meter = player.levels.listen((level) {
        if (mounted && id == _play) widget.world.voiceEnergy = level;
      });
    }
    var heard = false;
    try {
      final clip = player == null ? null : await voice?.moscow(said.ru);
      if (!mounted || id != _play) return;
      if (clip != null) {
        final rate = slowly ? slowPlaybackRate : 1.0;
        heard = await playClip(player!, clip, rate: rate);
        if (!mounted || id != _play) return;
        // A phone may still be opening its sound output. Try once more when
        // nothing has been heard at all.
        if (!heard && automatic && !talking) {
          await Future<void>.delayed(const Duration(milliseconds: 180));
          if (!mounted || id != _play) return;
          heard = await playClip(player, clip, rate: rate);
        }
      }
    } catch (_) {
      heard = false;
    }
    if (!mounted || id != _play) return;
    setState(_quiet);
    if (!heard && !automatic) _tell(_unheard, amiss: true);
  }

  void _tell(String? text, {bool amiss = false}) {
    if (!mounted) return;
    setState(() {
      message = text;
      this.amiss = amiss;
    });
    _listenToKeys();
  }

  void _understood(bool right) {
    if (!right) {
      book.assisted = true;
      translated = true;
      _tell('Pas tout à fait. Comparez avec la traduction.', amiss: true);
      return;
    }
    book.advance();
    widget.changed();
    translated = true;
    _tell('Oui, c’est ça !');
  }

  void _pick(int i) {
    final puzzle = a.puzzle!;
    if (puzzle.free) {
      book.quote(puzzle.choices[i]);
      solved = true;
      _tell(null);
      return;
    }
    if (i != puzzle.steps[picks.length].$2) {
      book.assisted = true;
      hint = true;
      _tell('Regardez bien l’indice et réessayez.', amiss: true);
      return;
    }
    picks.add(i);
    hint = false;
    solved = picks.length == puzzle.steps.length;
    _tell(solved ? 'Parfait !' : 'Верно!');
  }

  void _answered(bool alone) {
    if (!alone) book.assisted = true;
    book.advance();
    widget.changed();
    aloud = null;
    _reveal();
    _tell(null);
    _autoplaySoon();
  }

  void _speak(int done) {
    _silence();
    setState(() {
      message = null;
      given = done;
      aloud = (cityPhrase(a.say.ru, a.say.fr), cityPhrase(line.ru, line.fr));
    });
  }

  void _asked() {
    book.advance();
    widget.changed();
    widget.leave(a.errand!.done);
  }

  Widget _title(String s) => Text(_w(s), style: displayStyle(size: 18, color: ink));
  Widget _cap(String s) => Text(
    _w(s),
    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xff5240c0)),
  );
  Widget _note(String s) => Text(_w(s), style: _small);

  List<Widget> _listen() => [
    _note(a.need),
    _title(a.ask),
    for (final right in swap ? const [true, false] : const [false, true]) SoftChoice(_w(right ? a.right : a.wrong), () => _understood(right)),
  ];

  List<Widget> _errand() {
    final errand = a.errand!;
    return [
      _cap('À faire'),
      Row(
        children: [
          Icon(errandIcon(errand), color: purple, size: 25),
          const SizedBox(width: 11),
          Expanded(child: _title(errand.label)),
        ],
      ),
      _note(switch (errand.task) {
        Task.follow => '${a.who.label} marche devant et vous attend.',
        Task.ask => '${errand.who!.label} est dans ce quartier.',
        _ => 'Un repère vous montre l’endroit.',
      }),
    ];
  }

  List<Widget> _relay() => [_cap(a.errand?.label ?? ''), _note('Écoutez ${widget.person.label}, puis retrouvez ${a.who.label}.')];

  List<Widget> _puzzle(bool short) {
    final puzzle = a.puzzle!, at = picks.length;
    return [
      _title(puzzle.title),
      for (final letter in puzzle.note) _note(letter),
      if (!puzzle.free) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: at / puzzle.steps.length, minHeight: 6, color: purple, backgroundColor: const Color(0xffe8e6ee)),
        ),
        PhraseModel(puzzle.steps[at].$1, script: widget.prefs.script, short: short),
        if (hint) _note(puzzle.help),
      ],
      ChoiceGrid([for (final s in puzzle.choices) _w(s)], _pick),
    ];
  }

  List<Widget> _answer(bool short) => [
    if (!short) _cap('À vous de répondre'),
    PhraseBuilder(
      a.say,
      key: ValueKey(a.id),
      level: widget.level,
      script: widget.prefs.script,
      from: given,
      done: _answered,
      tell: (text) => _tell(text, amiss: text != null),
      hear: () => unawaited(_say(a.say)),
      speak: _speak,
      short: short,
    ),
  ];

  List<Widget> _outcome() => [_cap('Vous avez dit'), PhraseModel(a.say.ru, script: widget.prefs.script, hear: () => unawaited(_say(a.say))), _note(a.say.fr)];

  /// The one way on. Null while the player has something to answer.
  (IconData, String, VoidCallback)? get _next => aloud != null
      ? null
      : switch (_scene) {
          _Scene.errand => (LucideIcons.footprints, 'J’y vais', widget.leave),
          _Scene.relay => (LucideIcons.check, 'Compris', _asked),
          _Scene.outcome => (LucideIcons.arrowRight, 'Continuer', widget.close),
          _ => null,
        };

  @override
  Widget build(BuildContext context) {
    if (aloud case (final said, final cue)) {
      return StreetConversation(
        key: conversation,
        person: widget.person,
        course: widget.course,
        prefs: widget.prefs,
        world: widget.world,
        level: widget.level,
        player: widget.player,
        practice: said,
        cue: cue,
        done: given,
        keyboard: widget.keyboard,
        onTurn: (_, assisted) => _answered(!assisted),
        onLeave: widget.leave,
        onWords: (done) => setState(() {
          given = done;
          aloud = null;
        }),
      );
    }
    final now = _scene;
    final next = _next;
    return Focus(
      focusNode: keys,
      onKeyEvent: _key,
      child: LayoutBuilder(
        builder: (context, box) {
          final narrow = CloseUpPanel.width(box) < 340, short = CloseUpPanel.short(box);
          final rows = switch (now) {
            _Scene.listen => _listen(),
            _Scene.errand => _errand(),
            _Scene.relay => _relay(),
            _Scene.puzzle => _puzzle(short),
            _Scene.answer => _answer(short),
            _Scene.outcome => _outcome(),
          };
          return Stack(
            fit: StackFit.expand,
            children: [
              if (box.maxHeight > 228)
                SpeechBubble(
                  world: widget.world,
                  person: widget.person,
                  line: cityPhrase(line.ru, line.fr),
                  translated: translated,
                  script: widget.prefs.script,
                  speaking: talking,
                  pending: waiting,
                  slow: slow,
                  progress: progress,
                  replay: () => unawaited(_say(line)),
                  slower: () => unawaited(_say(line, slowly: true)),
                ),
              CloseUpPanel(
                box,
                keyboard: widget.keyboard,
                share: .5,
                children: [
                  Flexible(
                    child: Material(
                      key: const ValueKey('moscow-mission'),
                      color: const Color(0xfffefdfc),
                      elevation: 5,
                      borderRadius: BorderRadius.circular(21),
                      clipBehavior: Clip.antiAlias,
                      child: SingleChildScrollView(
                        key: ValueKey((now, picks.length)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (message case final text?) AnswerBand(_w(text), amiss: amiss),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (final (i, row) in rows.indexed) ...[if (i > 0) const SizedBox(height: 9), row],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (box.maxHeight > 325 && !widget.keyboard) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      children: [
                        CloseUpTool(LucideIcons.languages, translated ? 'Masquer' : 'Traduire', () {
                          if (!translated && now == _Scene.listen) book.assisted = true;
                          setState(() => translated = !translated);
                        }, narrow: narrow),
                        if (now == _Scene.puzzle && !hint && a.puzzle!.help.isNotEmpty)
                          CloseUpTool(LucideIcons.lightbulb, 'Indice', () {
                            book.assisted = true;
                            setState(() => hint = true);
                          }, narrow: narrow),
                      ],
                    ),
                  ],
                  if (next case (final icon, final label, final press)) ...[const SizedBox(height: 7), PrimaryAction(icon, label, press: press)],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
