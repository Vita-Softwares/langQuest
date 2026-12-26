part of 'journal.dart';

extension _Adventures on _Journal {
  Widget missionCard(Adventure a) {
    final lock = b.missionLock(a), done = b.done.contains(a.id);
    final state =
        lock ??
        (b.active == a
            ? 'En cours · Étape ${math.min(a.stage(b.step) + 1, a.steps)}/${a.steps}'
            : done
            ? 'Terminée'
            : b.paused.containsKey(a.id)
            ? 'En pause'
            : bands[a.band]);
    return line(
      a.title,
      lock != null
          ? Icons.lock_outline
          : a.arc >= 0
          ? Icons.movie_filter_outlined
          : Icons.explore_outlined,
      () {
        selected = a;
        open(Panel.detail);
      },
      sub: '${a.who.label} · ${zones[a.zone]}\n$state${a.arc < 0 ? '' : ' · ${arcs[a.arc]} · ${a.episode}'}',
      // What it is about: a title and a name said nothing of the story.
      note: lock == null ? a.need : null,
      color: lock != null
          ? _text
          : done
          ? _teal
          : _main,
    );
  }

  List<Widget> browse() {
    // A level chip filters the catalogue only. Progress comes from play.
    int priority(Adventure a) => b.done.contains(a.id)
        ? 5
        : b.active == a
        ? 0
        : b.missionLock(a) != null
        ? 4
        : a.band != b.band
        ? 3
        : a.zone == b.zone
        ? 1
        : 2;
    final source = switch (filter) {
      1 => b.paused.keys.map((i) => adventures[i - 1]),
      2 => b.done.toList().reversed.map((i) => adventures[i - 1]),
      3 => adventures.where((a) => a.arc >= 0),
      _ => adventures,
    };
    final list = source
        .where(
          (a) =>
              (storyFilter < 0 || a.band == storyFilter) &&
              (area < 0 || area == a.zone) &&
              (category.isEmpty || category == a.kind) &&
              '${a.title} ${a.who.label} ${a.need} ${a.cue.ru} ${a.cue.fr} ${a.say.ru} ${a.say.fr} ${zones[a.zone]} ${a.subtitle}'.toLowerCase().contains(
                query.toLowerCase(),
              ),
        )
        .toList();
    if (filter == 0) {
      final priorityById = {for (final a in list) a.id: priority(a)};
      list.sort((a, b) => (priorityById[a.id]! - priorityById[b.id]!) * 400 + a.id - b.id);
    }
    if (filter == 3) list.sort((a, b) => a.arc == b.arc ? a.episode - b.episode : a.arc - b.arc);
    return [
      chips(['Toutes', 'En pause', 'Terminées', 'Séries'], filter, (i) {
        filter = i;
        query = category = '';
        area = storyFilter = -1;
        limit = 16;
        input.clear();
        refresh();
      }),
      if (filter == 0) ...[
        cap(b.progress),
        if (b.band < 4) desc('8 missions différentes du niveau en cours ouvrent le suivant.'),
        chips(['Tout', ...bands], storyFilter + 1, (i) {
          storyFilter = i - 1;
          limit = 16;
          refresh();
        }),
      ],
      if (filter == 0 || filter == 3) ...[
        field(
          'Titre, personnage, russe ou français…',
          onChanged: (s) {
            query = s;
            refresh();
          },
        ),
        Wrap(
          spacing: 8,
          runSpacing: 5,
          children: [
            PopupMenuButton<int>(
              initialValue: area,
              onSelected: (i) {
                area = i;
                refresh();
              },
              itemBuilder: (_) => [
                for (final (i, n) in ['Partout', ...zones].indexed) PopupMenuItem(value: i - 1, child: Text(n)),
              ],
              child: Chip(label: Text(area < 0 ? 'Quartier' : zones[area]), avatar: const Icon(Icons.map_outlined)),
            ),
            PopupMenuButton<String>(
              initialValue: category,
              onSelected: (i) {
                category = i;
                refresh();
              },
              itemBuilder: (_) => [
                for (final k in ['', ...modes.keys]) PopupMenuItem(value: k, child: Text(modes[k] ?? 'Tout')),
              ],
              child: Chip(label: Text(modes[category] ?? 'Activité'), avatar: const Icon(Icons.tune)),
            ),
          ],
        ),
      ],
      cap(count(list.length, 'histoire')),
      if (list.isEmpty)
        desc(
          [
            'Essayez une autre sélection ou un autre niveau.',
            'Vous pouvez interrompre une histoire à tout moment.',
            'Votre première histoire terminée apparaîtra ici.',
            'Aucune série à proposer dans cette sélection.',
          ][filter],
        ),
      for (final a in list.take(limit)) missionCard(a),
      if (list.length > limit)
        action('Voir plus · ${list.length - limit}', () {
          limit += 16;
          refresh();
        }, soft: true),
    ];
  }

  /// One step of a mission. What it gave is kept under it: a story taken up
  /// again the next day used to say only « Étape 3 sur 3 ».
  Widget _step(int number, String text, {required bool done, required bool now, IconData? icon, List<Widget> kept = const []}) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done
              ? const Color(0xffd5f5e8)
              : now
              ? _main
              : const Color(0xffeceaf3),
        ),
        child: done
            ? const Icon(Icons.check_rounded, size: 19, color: Color(0xff075947))
            : icon != null
            ? Icon(icon, size: 17, color: now ? Colors.white : _text)
            : Text(
                '$number',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: now ? Colors.white : _text),
              ),
      ),
      const SizedBox(width: 11),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: stack([
            Text(
              w(text),
              style: TextStyle(fontSize: 15.5, height: 1.3, color: now || done ? ink : _text, fontWeight: now ? FontWeight.w800 : FontWeight.w600),
            ),
            ...kept,
          ], gap: 3),
        ),
      ),
    ],
  );

  /// The steps of [a], with what is already done. [step] below zero: none.
  Widget _plan(Adventure a, int step) {
    final at = step < 0 ? -1 : a.stage(step), heard = at > 0;
    return box([
      for (final (i, text) in a.plan(heard: heard).indexed)
        _step(
          i + 1,
          text,
          done: i < at,
          now: i == at,
          icon: i == 0
              ? Icons.hearing
              : i == a.steps - 1
              ? Icons.forum_outlined
              : heard
              ? errandIcon(a.errand!)
              : Icons.directions_walk,
          kept: [
            if (i < at && i == 0) ...[...written(a.cue.ru, size: 15.5), desc(a.cue.fr)],
            if (i < at && i == 1 && a.errand != null) desc(a.errand!.done),
          ],
        ),
    ]);
  }

  /// Goes on with the running mission: in front of whoever comes next when
  /// they are within reach, on foot otherwise.
  Widget _goOn(Adventure a) {
    final step = b.step, who = a.partner(step);
    final here = world.zone == a.zone && !world.inside;
    final label = a.plan()[math.min(a.stage(step), a.steps - 1)];
    if (step == 3) return action('Terminer la mission', () => complete(), icon: Icons.check);
    if (!here) return action('Aller à ${zones[a.zone]}', () => go(a.zone), icon: Icons.tram_rounded);
    if (who == null) return action('Y aller à pied', back, icon: Icons.directions_walk);
    if (world.reachable(who)) return action(label, () => go(a.zone, to: who, mission: true), icon: step == 0 ? Icons.hearing : Icons.forum_outlined);
    if (!b.known(who)) return action('Chercher ${who.label} à pied', back, icon: Icons.directions_walk);
    return action('Retrouver ${who.label}', () => go(a.zone, to: who, mission: true), icon: Icons.near_me);
  }

  List<Widget> detail() {
    final a = selected!, active = b.active == a, done = b.done.contains(a.id), resumed = b.paused[a.id];
    final prev = a.previous;
    return [
      hero(
        a.subtitle,
        a.title,
        '${a.who.label} · ${zones[a.zone]}\n${done ? 'Rejouer pour le plaisir · solde et choix conservés' : '+${a.reward} ₽  ·  +${30 + a.band * 10} XP${missionGifts[a.id] == null ? '' : '  ·  ${perks[missionGifts[a.id]!]}'}'}',
      ),
      if (prev != null) box([cap('Auparavant · ${prev.title}'), desc(prev.after)]),
      Text(
        w(a.need),
        style: const TextStyle(fontSize: 17, height: 1.35, color: ink, fontWeight: FontWeight.w600),
      ),
      if (b.missionLock(a) case final reason?) ...[
        line('Mission verrouillée', Icons.lock_outline, null, sub: reason),
        action('Retour aux missions', () => open(Panel.missions), soft: true),
      ] else if (!active) ...[
        _plan(a, resumed ?? -1),
        if (b.active != null)
          desc(b.replay ? 'La mission rejouée s’arrêtera : une partie rejouée n’est pas gardée.' : 'L’histoire en cours sera mise en pause.'),
        action(
          done
              ? 'Rejouer'
              : resumed != null
              ? 'Reprendre'
              : 'Accepter',
          () {
            b.start(a, replaying: done);
            final who = a.partner(b.step);
            if (world.zone != a.zone || world.inside) {
              go(a.zone);
            } else if (who != null && world.reachable(who)) {
              // The resident is right here: they speak at once.
              go(a.zone, to: who, mission: true);
            } else {
              back();
            }
          },
          icon: Icons.play_arrow_rounded,
        ),
      ] else ...[
        _plan(a, b.step),
        _goOn(a),
        action(
          b.replay ? 'Arrêter de rejouer' : 'Mettre en pause',
          () {
            final again = b.replay;
            b.pause();
            widget.announce?.call(again ? '« ${a.title} » : partie rejouée arrêtée.' : '« ${a.title} » est en pause. Reprenez-la dans Carnet, Missions.');
            back();
          },
          soft: true,
          icon: b.replay ? Icons.stop_rounded : Icons.pause_rounded,
        ),
      ],
      if (a.arc >= 0) ...[
        title(arcs[a.arc], size: 16),
        for (final x in (adventures.where((m) => m.arc == a.arc).toList()..sort((a, b) => a.episode - b.episode)))
          if (x != a && !b.done.contains(x.id))
            line('${x.episode}. ${x.title}', b.missionLock(x) == null ? Icons.play_circle_outline : Icons.lock_outline, () {
              selected = x;
              open(Panel.detail);
            }, sub: b.missionLock(x) ?? '${bands[x.band]} · ${x.who.label}'),
      ],
    ];
  }

  /// Closes the running mission and keeps what it gave for the closing
  /// screen. False while the film still needs its ending chosen.
  bool settle([String? ending]) {
    final a = selected!;
    if (a.id == 129 && ending == null && !b.replay) return false;
    final prior = b.band, before = b.xp;
    final item = missionGifts[a.id];
    final owned = item != null && b.collection.contains(item);
    // What was closed before: a district or a door a mission opens used to
    // open without a word.
    final closed = [
      for (int z = 0; z < zones.length; z++)
        if (b.placeLock(z) != null) z,
    ];
    final shut = [
      for (int z = 0; z < zones.length; z++)
        if (b.doorLock(z) != null) z,
    ];
    final rubles = b.finish(ending: ending);
    final first = b.xp > before;
    final follow = adventures.where((m) => m.arc == a.arc && a.arc >= 0 && m.episode == a.episode + 1 && !b.done.contains(m.id)).firstOrNull;
    outcome = (
      story: a,
      rubles: rubles,
      points: b.xp - before,
      level: b.band > prior,
      next: follow != null && b.missionLock(follow) == null ? follow : b.suggestions.firstOrNull,
      item: first ? item : null,
      refund: first && owned ? prices[item] : 0,
      opened: [
        for (final z in closed)
          if (b.placeLock(z) == null) zones[z],
        for (final z in shut)
          if (b.doorLock(z) == null && b.placeLock(z) == null) venues[z],
      ],
    );
    return true;
  }

  // A mission used to end on the notebook menu, with its reward in one thin
  // line above eleven rows of text. Give the ending a screen of its own.
  void complete([String? ending]) => open(settle(ending) ? Panel.reward : Panel.ending);

  Widget gain(String text, IconData icon, Color back, Color front) => DecoratedBox(
    decoration: BoxDecoration(color: back, borderRadius: BorderRadius.circular(30)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: front),
          const SizedBox(width: 6),
          Text(
            w(text),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: front),
          ),
        ],
      ),
    ),
  );

  List<Widget> finale() {
    final o = outcome;
    if (o == null) return home();
    final a = o.story, replayed = o.rubles == 0 && o.points == 0;
    final top = b.band == bands.length - 1;
    return [
      Row(
        children: [
          const MeloWidget(state: MeloState.celebrate, size: 76),
          const SizedBox(width: 6),
          Expanded(
            child: stack([cap(replayed ? 'Rejouée pour le plaisir' : 'Bravo !'), title(a.title, size: 22), desc('${a.who.label} · ${zones[a.zone]}')], gap: 3),
          ),
        ],
      ),
      if (!replayed)
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            gain('+${o.rubles} ₽', Icons.payments_outlined, const Color(0xffffe3a3), const Color(0xff764505)),
            gain('+${o.points} XP', Icons.bolt_rounded, const Color(0xffe7e3fc), _main),
            if (o.level) gain('Niveau ${bands[b.band]}', Icons.emoji_events_rounded, const Color(0xffd5f5e8), const Color(0xff075947)),
            if (o.item case final item?)
              gain(
                o.refund > 0 ? '${perks[item]} · déjà à vous, +${o.refund} ₽' : perks[item],
                Icons.card_giftcard_rounded,
                const Color(0xffffe3a3),
                const Color(0xff764505),
              ),
            for (final place in o.opened) gain('Ouvert · $place', Icons.lock_open_rounded, const Color(0xffd5f5e8), const Color(0xff075947)),
          ],
        ),
      if (!replayed)
        box([
          cap(o.level ? 'Niveau ${bands[b.band]} débloqué !' : b.progress),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: top ? b.levelCount / 72 : b.levelCount / CityBook.threshold,
              minHeight: 8,
              color: const Color(0xff35c98a),
              backgroundColor: const Color(0xffe8e6ee),
            ),
          ),
        ]),
      // What was established, before the next episode builds on it.
      if (a.after.isNotEmpty) box([cap('${arcs[a.arc]} · ${a.episode}'), desc(a.after)]),
      cap('Votre phrase'),
      prompt(a.say.ru, a.say.fr, reveal: true),
      action('Continuer la balade', back, icon: Icons.directions_walk_rounded),
      if (o.next case final next?) ...[cap(next.arc >= 0 && next.arc == a.arc ? 'La suite' : 'Ensuite'), missionCard(next)],
    ];
  }

  List<Widget> ending() => [
    title('Comment se termine le film ?'),
    for (final s in ['Témoignages des voisins', 'Nouvelle scène avec les habitants', 'Séance privée'])
      action(s, () => complete(s), soft: true, icon: Icons.movie),
  ];
  List<Widget> review() {
    final a = selected!;
    return [
      cap('Nouvelle rencontre · ${a.who.label}'),
      // The line it answers comes back first, as it would on the street.
      prompt((a.back ?? a.cue).ru, (a.back ?? a.cue).fr, reveal: widget.prefs.level == 1),
      box([
        PhraseBuilder(
          a.say,
          key: ValueKey(a.id),
          level: widget.prefs.level,
          script: script,
          hear: () => unawaited(read(a.say.ru)),
          tell: (text) => text == null ? refresh() : retry(text),
          done: (alone) {
            b.learn(a, independent: alone);
            final days = (b.due[a.id] ?? b.day + 1) - b.day;
            open(Panel.album, feedback: 'Bien joué ! Cette phrase reviendra ${days <= 1 ? 'demain' : 'dans $days jours'}.');
          },
        ),
      ]),
    ];
  }
}
