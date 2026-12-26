import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/typography.dart';
import 'neighborhood.dart';
import 'script.dart';

/// How an errand shows on its button, in the list of steps and, without 3D,
/// on the street.
IconData errandIcon(Errand errand) => switch ((errand.task, errand.thing)) {
  (_, final thing?) => thingIcon(thing),
  (Task.read, _) => LucideIcons.signpost,
  (Task.ask, _) => LucideIcons.messageCircleMore,
  (Task.follow, _) => LucideIcons.footprints,
  (Task.take || Task.act, _) => LucideIcons.flag,
};

IconData thingIcon(Thing thing) => switch (thing) {
  Thing.alarm => LucideIcons.alarmClock,
  Thing.badge => LucideIcons.award,
  Thing.ball => LucideIcons.volleyball,
  Thing.basket => LucideIcons.shoppingBasket,
  Thing.bell => LucideIcons.bell,
  Thing.binoculars => LucideIcons.binoculars,
  Thing.book => LucideIcons.bookOpen,
  Thing.box => LucideIcons.package,
  Thing.button => LucideIcons.circleDot,
  Thing.camera => LucideIcons.camera,
  Thing.coat => LucideIcons.shirt,
  Thing.cup => LucideIcons.coffee,
  Thing.doll => LucideIcons.toyBrick,
  Thing.drum => LucideIcons.drum,
  Thing.film => LucideIcons.film,
  Thing.fish => LucideIcons.fish,
  Thing.flag => LucideIcons.flag,
  Thing.flowers => LucideIcons.flower2,
  Thing.gloves => LucideIcons.hand,
  Thing.hat => LucideIcons.hatGlasses,
  Thing.headphones => LucideIcons.headphones,
  Thing.key => LucideIcons.keyRound,
  Thing.lamp => LucideIcons.lamp,
  Thing.letter => LucideIcons.mail,
  Thing.map => LucideIcons.map,
  Thing.mic => LucideIcons.mic,
  Thing.needle => LucideIcons.scissors,
  Thing.oars => LucideIcons.ship,
  Thing.phone => LucideIcons.smartphone,
  Thing.photo => LucideIcons.image,
  Thing.pie => LucideIcons.cakeSlice,
  Thing.plant => LucideIcons.sprout,
  Thing.poster => LucideIcons.scrollText,
  Thing.radio => LucideIcons.radio,
  Thing.scarf => LucideIcons.wind,
  Thing.skates => LucideIcons.snowflake,
  Thing.suitcase => LucideIcons.luggage,
  Thing.thread => LucideIcons.spool,
  Thing.token => LucideIcons.coins,
  Thing.tools => LucideIcons.wrench,
  Thing.umbrella => LucideIcons.umbrella,
  Thing.vase => LucideIcons.amphora,
  Thing.violin => LucideIcons.music,
};

/// The street sign of an errand, or the paper it is about, seen from close
/// up, and what it says.
Future<void> showStreetSign(BuildContext context, Errand errand, ScriptDisplay script) => showDialog<void>(
  context: context,
  builder: (dialog) {
    final written = cityLine(script, errand.sign);
    final paper = errand.thing != null;
    return AlertDialog(
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: Color(paper ? 0xfffff3d6 : 0xff1f4fa3), borderRadius: BorderRadius.circular(14)),
            child: Container(
              margin: const EdgeInsets.all(5),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
              decoration: BoxDecoration(
                border: Border.all(color: Color(paper ? 0xffe2c988 : 0xffffffff), width: 2.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Text(
                    written.lead,
                    textAlign: TextAlign.center,
                    style: displayStyle(size: 27, color: Color(paper ? 0xff2b2350 : 0xffffffff)),
                  ),
                  if (written.under case final under?)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        under,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(paper ? 0xff645a80 : 0xffd6e4ff), fontSize: 15),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(cityLabel(script, errand.done), style: const TextStyle(fontSize: 16, height: 1.35, fontWeight: FontWeight.w600)),
        ],
      ),
      actions: [FilledButton(onPressed: () => Navigator.pop(dialog), child: const Text('Compris'))],
    );
  },
);
