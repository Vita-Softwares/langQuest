part of 'neighborhood.dart';

class Resident {
  const Resident(this.job, this.bio, this.play, this.ru, this.fr, this.answer, this.translation);
  final String job, bio, play, ru, fr, answer, translation;
}

const zones = [
  'Place Iskra',
  'Étangs propres',
  'Marché de l’Horloge',
  'Cour de brique',
  'Parc Orbite',
  'Gare centrale',
  'Foire d’Izmaïlovo',
  'Parc Sokolniki',
  'Quai de la Moskova',
];
const venues = [
  'Cinéma Iskra',
  'Café du lac',
  'Librairie',
  'Atelier de Zoya',
  'Planétarium',
  'Hall de la gare',
  'Atelier de poterie',
  'Club de sport',
  'Salon du bateau',
];
const highlights = [
  'Tramway · Studio radio',
  'Étang · Jardin · Kiosque',
  'Fruits · Boulangerie · Horloger',
  'Garage · Clinique · Couture',
  'Fusée · Robotique · Studio son',
  'Trains · Hôtel · Poste',
  'Marionnettes · Poterie · Tissage',
  'Piste · Mur d’escalade · Patins',
  'Bateau · Thé · Oiseaux',
];
const hosts = [Neighbor.lev, Neighbor.dima, Neighbor.nina, Neighbor.zoya, Neighbor.inga, Neighbor.katya, Neighbor.yuri, Neighbor.polina, Neighbor.marina];
const cityGrid = [4, 5, 6, 1, 2, 7, 0, 3, 8];
const bands = ['A1', 'A2', 'B1', 'B2', 'C1'];
const arcs = ['La dernière image', 'Une nuit sans lumière', 'Le chœur de minuit', 'Le renard rebelle', 'Premiers pas sur la glace', 'Musique sur la Moskova'];
const modes = {'H': 'Enquête', 'L': 'Écoute', 'P': 'Spectacle', 'C': 'Conversation', 'T': 'Itinéraire', 'M': 'Création', 'S': 'Sport', 'B': 'Commerce'};
const directions = ['nord', 'est', 'sud', 'ouest'];
int? neighborZone(int zone, int edge) {
  final i = cityGrid.indexOf(zone);
  if (edge == 1 && i % 3 == 2 || edge == 3 && i % 3 == 0) return null;
  final j = i + const [-3, 1, 3, -1][edge];
  return j >= 0 && j < 9 ? cityGrid[j] : null;
}

/// World coordinates are shared by the collision map, the HUD and WebGL.
enum StreetShop {
  bank(0, 'Banque', 'БАНК', Offset(5.88, .42)),
  work(5, 'Agence pour l’emploi', 'РАБОТА', Offset(-5.88, .42)),
  clothes(2, 'Vêtements', 'ОДЕЖДА', Offset(-2.8, 5.14)),
  hats(2, 'Chapellerie', 'ШЛЯПЫ', Offset(2.8, 5.14)),
  bags(2, 'Maroquinerie', 'СУМКИ', Offset(5.88, .42)),
  furniture(2, 'Magasin de meubles', 'МЕБЕЛЬ', Offset(-5.88, .42)),
  home(1, 'Mon appartement', 'МОЙ ДОМ', Offset(10.23, 3.16));

  const StreetShop(this.zone, this.label, this.sign, this.pos);
  final String label, sign;
  final Offset pos;
  final int zone;
  bool get side => pos.dx.abs() > 5;
  String get direction => side ? (pos.dx > 0 ? 'à droite' : 'à gauche') : (pos.dx < 0 ? 'devant à gauche' : 'devant à droite');
}

const vendors = {2: StreetShop.clothes, 3: StreetShop.hats, 4: StreetShop.bags, 5: StreetShop.clothes};
const prices = [0, 0, 240, 180, 290, 450];
