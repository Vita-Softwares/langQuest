import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/backend/speech_check.dart';
import 'city_controls.dart';
import 'dialogue.dart';
import 'neighborhood.dart';

const _soft = Color(0xffe7e3fc), _onSoft = Color(0xff5240c0), _quiet = Color(0xff544e6b);

/// A choice as wide as the panel, or as wide as its column.
class SoftChoice extends StatelessWidget {
  const SoftChoice(this.label, this.press, {super.key, this.size = 15.5});
  final String label;
  final VoidCallback? press;
  final double size;
  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: _soft,
      foregroundColor: _onSoft,
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    ),
    onPressed: press,
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(fontWeight: FontWeight.w700, fontSize: size, height: 1.2),
    ),
  );
}

/// Choices in two columns, or in one when a label is long.
class ChoiceGrid extends StatelessWidget {
  const ChoiceGrid(this.labels, this.press, {super.key});
  final List<String> labels;
  final ValueChanged<int> press;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = labels.any((s) => s.length > 18);
      final width = wide ? box.maxWidth : (box.maxWidth - 8) / 2;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final (i, s) in labels.indexed) SizedBox(width: width, child: SoftChoice(s, () => press(i)))],
      );
    },
  );
}

/// A Russian sentence to say: the whole of it, with the words to produce now
/// in colour. [at] null: nothing is set apart.
class PhraseModel extends StatelessWidget {
  const PhraseModel(this.ru, {super.key, required this.script, this.at, this.count = 1, this.hear, this.short = false});
  final String ru;
  final ScriptDisplay script;
  final int? at;
  final int count;
  final VoidCallback? hear;

  /// Written once, in the alphabet the learner reads first.
  final bool short;

  Widget _written(ScriptDisplay display, TextStyle style) {
    final steps = phraseSteps(ru);
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, (token, step)) in steps.indexed)
            TextSpan(
              text: '${i == 0 ? '' : ' '}${cityLabel(display, token)}',
              style: at == null || step < at!
                  ? null
                  : step < at! + count
                  ? const TextStyle(color: purple)
                  : const TextStyle(color: Color(0xff8d889e)),
            ),
        ],
      ),
      style: style,
    );
  }

  @override
  Widget build(BuildContext context) {
    final both = !short && cityLine(script, ru).under != null;
    return Row(
      children: [
        if (hear != null) ...[
          IconButton.filledTonal(
            onPressed: hear,
            tooltip: 'Écouter la phrase',
            style: IconButton.styleFrom(backgroundColor: const Color(0xffedeaff), foregroundColor: purple),
            icon: const Icon(LucideIcons.volume2, size: 21),
          ),
          const SizedBox(width: 9),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _written(script, const TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.w700, height: 1.25)),
              if (both)
                _written(script.latinLeads ? ScriptDisplay.nativeOnly : ScriptDisplay.latinOnly, const TextStyle(color: _quiet, fontSize: 14, height: 1.3)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Puts a Russian sentence together: one word at a time at the first level,
/// from the words in disorder at the others, or typed.
class PhraseBuilder extends StatefulWidget {
  const PhraseBuilder(
    this.line, {
    super.key,
    required this.level,
    required this.script,
    required this.done,
    required this.tell,
    this.from = 0,
    this.hear,
    this.speak,
    this.short = false,
  });
  final Line line;
  final int level;

  /// Words already said aloud, at the first level.
  final int from;
  final ScriptDisplay script;

  /// The sentence is there. True when it was written without any help.
  final ValueChanged<bool> done;

  /// What went wrong with the last try. Null once it is put right.
  final ValueChanged<String?> tell;

  /// Reads the whole sentence aloud.
  final VoidCallback? hear;

  /// Says it aloud instead, going on from the words already given.
  final ValueChanged<int>? speak;

  /// Keeps to the sentence and the words, for a short screen.
  final bool short;
  @override
  State<PhraseBuilder> createState() => _PhraseBuilderState();
}

class _PhraseBuilderState extends State<PhraseBuilder> {
  final input = TextEditingController();
  final random = math.Random();
  final picks = <int>[];
  late List<String> pieces;
  late List<int> shuffled;
  bool typing = false, hint = false;
  late bool swap = random.nextBool();
  bool get beginner => widget.level == 1;

  @override
  void initState() {
    super.initState();
    _deal();
    if (beginner) picks.addAll(List.generate(widget.from.clamp(0, pieces.length - 1), (i) => i));
  }

  @override
  void didUpdateWidget(PhraseBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.line == widget.line && oldWidget.level == widget.level) return;
    _deal();
    hint = false;
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void _deal() {
    final words = missionWords(widget.line.ru);
    final length = beginner ? 1 : (words.length / 7).ceil().clamp(1, 20);
    pieces = [for (int i = 0; i < words.length; i += length) words.sublist(i, math.min(words.length, i + length)).join(' ')];
    shuffled = List.generate(pieces.length, (i) => i)..shuffle(random);
    if (shuffled.length > 1 && shuffled.indexed.every((p) => p.$1 == p.$2)) shuffled.add(shuffled.removeAt(0));
    picks.clear();
    input.clear();
  }

  void _switch() {
    input.clear();
    widget.tell(null);
    setState(() => typing = !typing);
  }

  // One word at a time. A mistake only asks for the current word again.
  void _word(String value) {
    if (!saysRussian(value, pieces[picks.length])) {
      widget.tell('Encore une fois !');
      return;
    }
    setState(() {
      picks.add(picks.length);
      input.clear();
      swap = random.nextBool();
    });
    if (picks.length < pieces.length) {
      widget.tell(null);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    widget.done(false);
  }

  void _check(String answer) {
    if (saysRussian(answer, widget.line.ru)) {
      FocusManager.instance.primaryFocus?.unfocus();
      widget.done(typing && !hint);
      return;
    }
    setState(() {
      hint = true;
      picks.clear();
    });
    widget.tell('Presque ! Comparez avec le modèle et réessayez.');
  }

  Widget _field(String placeholder, ValueChanged<String> send) => TextField(
    controller: input,
    autofocus: true,
    maxLength: 240,
    style: const TextStyle(color: ink),
    textInputAction: TextInputAction.send,
    onSubmitted: send,
    decoration: InputDecoration(
      hintText: placeholder,
      counterText: '',
      filled: true,
      fillColor: const Color(0xfff3f1fa),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    ),
  );

  Widget _confirm(String label, VoidCallback? press) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: purple,
      foregroundColor: Colors.white,
      disabledBackgroundColor: const Color(0xffe8e6ee),
      disabledForegroundColor: _quiet,
      minimumSize: const Size(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    ),
    onPressed: press,
    icon: const Icon(Icons.check, size: 19),
    label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
  );

  Widget _meaning() => Text(
    widget.line.fr,
    style: const TextStyle(color: ink, fontSize: 16.5, fontWeight: FontWeight.w700, height: 1.25),
  );

  List<Widget> _firstWords() {
    final at = math.min(picks.length, pieces.length - 1), word = pieces[at];
    final other = shuffled.where((i) => spokenWords(pieces[i]) != spokenWords(word)).firstOrNull;
    final options = [word, if (other != null) pieces[other]];
    return [
      _meaning(),
      PhraseModel(widget.line.ru, script: widget.script, at: at, hear: widget.hear, short: widget.short),
      if (!widget.short)
        Row(
          children: [
            Text(
              'Mot ${at + 1} sur ${pieces.length}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _onSoft),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(value: picks.length / pieces.length, minHeight: 6, color: purple, backgroundColor: const Color(0xffe8e6ee)),
              ),
            ),
          ],
        ),
      if (typing) ...[
        _field('Un mot en russe ou en latin', _word),
        _confirm('Valider ce mot', () => _word(input.text)),
      ] else
        Row(
          children: [
            for (final (i, s) in (swap ? options.reversed : options).indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: SoftChoice(cityLabel(widget.script, s), () => _word(s), size: 17)),
            ],
          ],
        ),
    ];
  }

  List<Widget> _allWords() => [
    _meaning(),
    if (hint) PhraseModel(widget.line.ru, script: widget.script, hear: widget.hear, short: widget.short),
    if (typing)
      _field('En russe ou en lettres latines', _check)
    else ...[
      Container(
        constraints: const BoxConstraints(minHeight: 46),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.fromLTRB(13, 5, 3, 5),
        decoration: BoxDecoration(color: const Color(0xfff3f1fa), borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            Expanded(
              child: Text(
                picks.isEmpty ? 'Remettez les mots dans l’ordre.' : cityLabel(widget.script, picks.map((i) => pieces[i]).join(' ')),
                style: TextStyle(color: picks.isEmpty ? _quiet : ink, fontSize: picks.isEmpty ? 14.5 : 17, fontWeight: picks.isEmpty ? null : FontWeight.w600),
              ),
            ),
            if (picks.isNotEmpty)
              IconButton(
                tooltip: 'Annuler le dernier mot',
                onPressed: () => setState(picks.removeLast),
                icon: const Icon(LucideIcons.delete, size: 20, color: _onSoft),
              ),
          ],
        ),
      ),
      Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          for (final i in shuffled)
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: ink,
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 13),
                side: const BorderSide(color: Color(0xffd5d0ec)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
              ),
              onPressed: picks.contains(i) ? null : () => setState(() => picks.add(i)),
              child: Text(cityLabel(widget.script, pieces[i]), style: const TextStyle(fontSize: 16)),
            ),
        ],
      ),
    ],
    _confirm('Valider', !typing && picks.length != pieces.length ? null : () => _check(typing ? input.text : picks.map((i) => pieces[i]).join(' '))),
  ];

  @override
  Widget build(BuildContext context) {
    Widget tool(IconData icon, String text, VoidCallback press) => TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: _onSoft,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      onPressed: press,
      icon: Icon(icon, size: 17),
      label: Text(text),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in (beginner ? _firstWords() : _allWords()).indexed) ...[if (i > 0) const SizedBox(height: 9), row],
        const SizedBox(height: 2),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            if (!beginner && !hint)
              tool(LucideIcons.lightbulb, 'Indice', () {
                setState(() => hint = true);
                widget.hear?.call();
              }),
            tool(typing ? LucideIcons.layoutGrid : LucideIcons.keyboard, typing ? 'Mots' : 'Écrire', _switch),
            if (widget.speak != null) tool(LucideIcons.mic, 'Parler', () => widget.speak!(beginner ? picks.length : 0)),
          ],
        ),
      ],
    );
  }
}
