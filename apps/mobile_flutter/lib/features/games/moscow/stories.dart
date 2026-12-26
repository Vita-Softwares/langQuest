part of 'neighborhood.dart';

/// Every mission, by number. Saves and links between episodes go by [Adventure.id]:
/// a number is never reused and never changes.
///
/// A mission is one small story, told whole in one entry of `stories/<quartier>.dart`:
///
/// 1. `need`: who needs what, and why. The player reads it before accepting.
/// 2. `cue`: what the resident says. `ask` checks that it was understood, with the `right` reading and a `wrong` one.
/// 3. `errand`: what that sends the player to do on the street, and `back`, what the resident says on their return.
///    Optional: some missions are only a conversation.
/// 4. `puzzle`: something to sort out together before answering. Optional.
/// 5. `say`: what the player answers. Their own line, never the resident's said back.
/// 6. `reaction`: what the resident makes of it. `after`, in a series, is what the story has established.
///
/// Each step follows from the one before. The errand is what the cue asked for, and the answer brings back what the
/// errand found. `test/moscow_stories_test.dart` checks what a reader would trip on.
final List<Adventure> adventures = [..._iskra, ..._etangs, ..._marche, ..._brique, ..._orbite, ..._gare, ..._foire, ..._sokolniki, ..._quai]
  ..sort((a, b) => a.id - b.id);

/// A Russian line and what it means.
class Line {
  const Line(this.ru, this.fr);
  final String ru, fr;
}

class Adventure {
  const Adventure(
    this.id,
    this.zone,
    this.band,
    this.who,
    this.kind,
    this.title, {
    this.arc = -1,
    this.episode = 0,
    required this.need,
    required this.cue,
    required this.ask,
    required this.right,
    required this.wrong,
    this.errand,
    this.back,
    this.puzzle,
    required this.say,
    required this.reaction,
    this.after = '',
  });
  final int id, zone, band, arc, episode;
  final Neighbor who;
  final String kind, title, need, ask, right, wrong, after;
  final Line cue, say, reaction;
  final Line? back;
  final Errand? errand;
  final Puzzle? puzzle;

  String get subtitle => '${bands[band]} · ${modes[kind]}${arc < 0 ? '' : ' · ${arcs[arc]} · $episode'}';
  int get reward => 55 + band * 20 + (arc < 0 ? 0 : 25);

  /// Listening and answering, with the errand between them when there is one.
  int get steps => errand == null ? 2 : 3;

  /// What the player is asked to do, in order.
  List<String> get plan => ['Écouter ${who.label}', if (errand != null) errand!.label, 'Répondre à ${who.label}'];

  /// Where a saved [step] (0: listen, 1: errand, 2: answer, 3: done) stands in [plan].
  int stage(int step) => errand == null && step > 0 ? math.max(1, step - 1) : step;

  /// The episode before this one, in a series.
  Adventure? get previous => arc < 0 || episode < 2 ? null : adventures.firstWhere((m) => m.arc == arc && m.episode == episode - 1);

  /// The resident this step speaks to. Null when it happens at a place on the street.
  Neighbor? partner(int step) => step == 1 && errand != null ? errand!.who : who;
}

enum Task {
  /// Pick up an object.
  take,

  /// Read a sign painted in Russian.
  read,

  /// Do something on the spot.
  act,

  /// Ask another resident of the district.
  ask,

  /// Walk behind the resident.
  follow,
}

/// What a mission sends the player to do between two conversations.
class Errand {
  const Errand.take(this.label, Thing this.thing, Offset this.at, this.done) : task = Task.take, sign = '', who = null, line = null;
  const Errand.read(this.label, this.sign, Offset this.at, this.done) : task = Task.read, thing = null, who = null, line = null;
  const Errand.act(this.label, Offset this.at, this.done, [this.thing]) : task = Task.act, sign = '', who = null, line = null;
  const Errand.ask(this.label, Neighbor this.who, Line this.line, this.done) : task = Task.ask, sign = '', thing = null, at = null;
  const Errand.follow(this.label, Offset this.at, this.done) : task = Task.follow, sign = '', thing = null, who = null, line = null;
  final Task task;

  /// The button, and what [done] tells the player once it is pressed.
  final String label, done;

  /// What the street sign says, in Russian.
  final String sign;

  /// What stands on the spot.
  final Thing? thing;

  /// Where on the street. Null when somebody is to be asked.
  final Offset? at;

  /// Who to ask, and their answer.
  final Neighbor? who;
  final Line? line;
}

/// Something to sort out with the resident before answering.
class Puzzle {
  const Puzzle(this.title, this.choices, this.steps, {this.help = '', this.note = const []});

  /// Every choice is good, and the player's own is kept.
  const Puzzle.free(this.title, this.choices) : steps = const [], help = '', note = const [];
  final String title, help;

  /// What stays in view the whole time, such as two letters to compare.
  final List<String> choices, note;

  /// What is said at each step, and the choice it calls for.
  final List<(String, int)> steps;
  bool get free => steps.isEmpty;
}

/// The objects of the errands. The 3D scene (`tool/moscow/things.js`) has a model under each name.
enum Thing {
  alarm,
  badge,
  ball,
  basket,
  bell,
  binoculars,
  book,
  box,
  button,
  camera,
  coat,
  cup,
  doll,
  drum,
  film,
  fish,
  flag,
  flowers,
  gloves,
  hat,
  headphones,
  key,
  lamp,
  letter,
  map,
  mic,
  needle,
  oars,
  phone,
  photo,
  pie,
  plant,
  poster,
  radio,
  scarf,
  skates,
  suitcase,
  thread,
  token,
  tools,
  umbrella,
  vase,
  violin,
}
