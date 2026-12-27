import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/typography.dart';
import 'city_controls.dart';
import 'dialogue.dart';
import 'neighborhood.dart';

/// A face-to-face with a resident. The screen puts it on hold while a sheet
/// is open over it.
abstract interface class CloseUp {
  /// Stops the voice before a sheet opens. False while it cannot be left.
  bool openSettings();

  /// Says the current line once the sheet has closed, if it changed what is
  /// said ([changed]) or covered a line nobody has heard yet.
  void resumePrompt({bool changed});
}

/// What the learner answers with: under the resident on a phone, beside them
/// on a wide screen.
class CloseUpPanel extends StatelessWidget {
  const CloseUpPanel(this.box, {super.key, required this.keyboard, required this.children, this.share = .41});
  final BoxConstraints box;
  final bool keyboard;
  final List<Widget> children;

  /// How much of a tall screen it may take.
  final double share;

  static bool wide(BoxConstraints box) => box.maxWidth > box.maxHeight * 1.12;

  /// A phone held sideways: the panel has one side from top to bottom, and
  /// the speech bubble goes over the resident on the other.
  static bool sideways(BoxConstraints box) => wide(box) && box.maxHeight < 500;

  /// Too short for everything: what is not needed to answer gives way.
  static bool short(BoxConstraints box) => box.maxHeight < 620;
  static double width(BoxConstraints box) => math.min(430.0, wide(box) ? math.max(310.0, box.maxWidth * .46) : box.maxWidth - 28);

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final h = box.maxHeight, across = wide(box), size = width(box);
    final bottom = math.max(pad.bottom, keyboard ? 7.0 : 16.0);
    // With the keyboard up the street is hidden anyway: give the room to
    // the word being typed. It was squeezed to a strip above the field.
    // A short screen gives it to the buttons: they come after the words.
    final maxHeight = math.max(
      80.0,
      (!keyboard && sideways(box)
              ? h - pad.top - 66
              : h *
                    (keyboard
                        ? .66
                        : across
                        ? math.max(.49, share)
                        : h < 700
                        ? math.max(.62, share)
                        : share)) -
          bottom,
    );
    return Positioned(
      left: across ? math.max(pad.left, 15) : (box.maxWidth - size) / 2,
      bottom: bottom,
      width: size,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: math.max(122, maxHeight)),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      ),
    );
  }
}

/// A help button under the panel of a close-up.
class CloseUpTool extends StatelessWidget {
  const CloseUpTool(this.icon, this.label, this.press, {super.key, this.narrow = false});
  final IconData icon;
  final String label;
  final VoidCallback? press;
  final bool narrow;
  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: TextButton.styleFrom(
      elevation: 2,
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xff42349a),
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      minimumSize: const Size(0, 42),
      padding: EdgeInsets.symmetric(horizontal: narrow ? 8 : 13),
    ),
    onPressed: press,
    icon: Icon(icon, size: 17),
    label: Text(label),
  );
}

/// The speech pointer uses the same projection as the two 3D renderers.
/// Only the pointer and position change during the camera move.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({
    super.key,
    required this.world,
    required this.person,
    required this.line,
    required this.translated,
    required this.script,
    required this.speaking,
    required this.pending,
    required this.slow,
    required this.progress,
    required this.replay,
    required this.slower,
    this.voiced = true,
  });
  final Neighborhood world;
  final Neighbor person;
  final Phrase line;
  final bool translated, speaking, pending, slow;

  /// How the line is written: the app's choice for the course.
  final ScriptDisplay script;
  final ValueNotifier<double> progress;
  final VoidCallback? replay, slower;
  // Whether this line has a voice. Without one, no listening button is shown.
  final bool voiced;

  Widget _words(String words) {
    const style = TextStyle(fontSize: 19, height: 1.24, color: ink, fontWeight: FontWeight.w700);
    if (!speaking || world.reduced) return Text(words, style: style);
    return ValueListenableBuilder<double>(
      valueListenable: progress,
      builder: (context, p, _) {
        final at = (words.length * p).floor().clamp(0, words.length);
        final start = at == 0 ? 0 : words.lastIndexOf(' ', at - 1) + 1;
        final next = words.indexOf(' ', at);
        final end = next == -1 ? words.length : next;
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(text: words.substring(0, start)),
              TextSpan(
                text: words.substring(start, end),
                style: const TextStyle(color: purple, backgroundColor: Color(0xffebe6ff)),
              ),
              TextSpan(
                text: words.substring(end),
                style: const TextStyle(color: Color(0xff635f77)),
              ),
            ],
          ),
          style: style,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final written = cityLine(script, line.ru, line.latin);
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth, h = box.maxHeight;
        final sideways = CloseUpPanel.sideways(box);
        final wide = CloseUpPanel.wide(box) && !sideways;
        final top = pad.top + (sideways ? 12 : 69);
        // Sideways, it stands between the panel and the settings button.
        final beside = math.max(pad.left, 15) + CloseUpPanel.width(box) + 12, edge = w - pad.right - 74;
        final width = sideways ? (edge - beside).clamp(230.0, 364.0) : math.min(wide ? w * .46 : w - 30, 364.0);
        // The other alphabet is the first to go on a short screen.
        final short = CloseUpPanel.short(box) || translated && line.fr.isNotEmpty && h < 700;
        return AnimatedBuilder(
          animation: world.framing,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 3, 10, 13),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        person.label,
                        overflow: TextOverflow.ellipsis,
                        style: displayStyle(size: 17, color: purple),
                      ),
                    ),
                    if (voiced) ...[
                      IconButton(
                        onPressed: replay,
                        tooltip: 'Réécouter',
                        icon: pending
                            ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, semanticsLabel: 'Préparation de la voix'))
                            : Icon(speaking && !slow ? LucideIcons.audioLines : LucideIcons.volume2, size: 21),
                        style: IconButton.styleFrom(foregroundColor: purple, backgroundColor: speaking && !slow ? const Color(0xffebe6ff) : null),
                      ),
                      Tooltip(
                        message: 'Ralentir',
                        child: TextButton.icon(
                          onPressed: slower,
                          icon: const Icon(LucideIcons.snail, size: 19),
                          label: const Text('Lent'),
                          style: TextButton.styleFrom(foregroundColor: purple, backgroundColor: slow ? const Color(0xffebe6ff) : null),
                        ),
                      ),
                    ] else
                      const SizedBox(height: 40),
                  ],
                ),
                Flexible(
                  child: SingleChildScrollView(
                    key: ValueKey((line.ru, translated)),
                    padding: const EdgeInsets.only(right: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(liveRegion: true, child: _words(written.lead)),
                        if (written.under case final under? when !short)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(under, style: const TextStyle(fontSize: 14, color: Color(0xff625e76))),
                          ),
                        if (translated && line.fr.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              line.fr,
                              style: const TextStyle(fontSize: 15, color: Color(0xff483899), fontWeight: FontWeight.w600),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          builder: (context, child) {
            final head = StreetCamera(box.biggest, world).point(world.people[person]!.pos, 1.92);
            final left = sideways
                ? (head.dx - width * .5).clamp(edge - width - .001 < beside ? edge - width - .001 : beside, edge - width + .001)
                : wide
                ? 15.0
                : (head.dx - width * .5).clamp(15.0, w - width - 15 + .001);
            final bottom = sideways
                ? math.max(top + 112, h * .42)
                : wide
                ? top + math.min(210.0, math.max(94.0, (h - top) * .51))
                : math.max(math.max(top + 100, h < 700 ? h * .365 : 0), math.min(head.dy - 18, h * .46));
            final x = (head.dx - left).clamp(30.0, width - 30);
            return Stack(
              children: [
                Positioned(
                  left: left,
                  width: width,
                  top: wide || sideways ? top : null,
                  bottom: wide || sideways ? null : h - bottom,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: bottom - top),
                    child: CustomPaint(key: const ValueKey('moscow-bubble'), painter: _BubbleShape(x, wide), child: child),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _BubbleShape extends CustomPainter {
  const _BubbleShape(this.x, this.wide);
  final double x;
  final bool wide;
  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height, r = size.width;
    final body = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(23)));
    final tail = wide
        ? (Path()
            ..moveTo(r - 1, y * .42)
            ..lineTo(r + 15, y * .56)
            ..lineTo(r - 1, y * .66)
            ..close())
        : (Path()
            ..moveTo(x - 14, y - 1)
            ..quadraticBezierTo(x - 9, y + 8, x + 2, y + 16)
            ..quadraticBezierTo(x + 4, y + 8, x + 13, y - 1)
            ..close());
    final path = Path.combine(PathOperation.union, body, tail);
    canvas.drawShadow(path, const Color(0x990e0d28), 8, true);
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_BubbleShape old) => old.x != x || old.wide != wide;
}
