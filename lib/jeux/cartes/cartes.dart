/// Cartes et piles, sans écran : communes aux jeux de cartes.
library;

import 'dart:math';

/// Dans l'ordre des quatre places à monter (maquettes/ecrans.html).
enum Enseigne {
  coeur('cœur'),
  pique('pique'),
  carreau('carreau'),
  trefle('trèfle');

  const Enseigne(this.nom);

  final String nom;

  bool get rouge => this == coeur || this == carreau;
}

/// Une des 52 cartes ; [id] suffit à la garder sur le téléphone.
extension type const Carte(int id) {
  Carte.de(int rang, Enseigne enseigne) : this(enseigne.index * 13 + rang - 1);

  /// De 1 (as) à 13 (roi).
  int get rang => id % 13 + 1;
  Enseigne get enseigne => Enseigne.values[id ~/ 13];
  bool get rouge => enseigne.rouge;

  /// Ce qui est écrit dans le coin.
  String get marque => switch (rang) {
    1 => 'A',
    11 => 'V',
    12 => 'D',
    13 => 'R',
    _ => '$rang',
  };

  String get nom {
    final valeur = switch (rang) {
      1 => 'As',
      11 => 'Valet',
      12 => 'Dame',
      13 => 'Roi',
      _ => '$rang',
    };
    return '$valeur de ${enseigne.nom}';
  }

  /// Un jeu complet mélangé.
  static List<Carte> melange(Random hasard) =>
      List.generate(52, Carte.new)..shuffle(hasard);
}

/// Une pile : la dernière carte est celle du dessus, les [cachees] premières
/// sont face contre table.
class Pile {
  Pile([List<Carte>? cartes, this.cachees = 0]) : cartes = cartes ?? [];

  final List<Carte> cartes;
  int cachees;

  int get longueur => cartes.length;
  bool get vide => cartes.isEmpty;
  Carte? get dessus => vide ? null : cartes.last;
}
