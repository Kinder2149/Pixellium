/// Règles du Solitaire (Klondike), sans écran.
library;

import 'dart:math';

import '../cartes/cartes.dart';

/// Un coup, gardé pour pouvoir l'annuler et compter les points.
class Coup {
  const Coup(
    this.de,
    this.vers,
    this.nombre, {
    this.retournee = false,
    this.points = 0,
  });

  final int de, vers, nombre;

  /// Le coup a découvert la carte restée sur la colonne de départ.
  final bool retournee;

  /// Points réellement gagnés ou perdus : ce que l'annulation reprend.
  final int points;

  List<int> enDonnees() => [de, vers, nombre, retournee ? 1 : 0, points];
}

class PartieSolitaire {
  PartieSolitaire._(
    this.tirage,
    this.piles,
    this.historique, [
    this.points = 0,
  ]);

  /// Distribution : sept colonnes de 1 à 7 cartes, seule la dernière visible ;
  /// le reste à la pioche.
  factory PartieSolitaire(int tirage, [Random? hasard]) {
    final jeu = Carte.melange(hasard ?? Random());
    final piles = List.generate(nombrePiles, (_) => Pile());
    for (var c = 0; c < 7; c++) {
      final colonne = piles[premiereColonne + c];
      for (var i = 0; i <= c; i++) {
        colonne.cartes.add(jeu.removeLast());
      }
      colonne.cachees = c;
    }
    piles[pioche].cartes.addAll(jeu);
    piles[pioche].cachees = jeu.length;
    return PartieSolitaire._(tirage, piles, []);
  }

  static const pioche = 0;
  static const defausse = 1;
  static const premiereFondation = 2;
  static const premiereColonne = 6;
  static const nombrePiles = 13;

  /// Cartes retournées à chaque appui sur la pioche : 1 ou 3.
  final int tirage;
  final List<Pile> piles;
  final List<Coup> historique;

  /// Jamais sous zéro.
  int points;

  static bool estFondation(int pile) =>
      pile >= premiereFondation && pile < premiereColonne;
  static bool estColonne(int pile) => pile >= premiereColonne;

  int get coups => historique.length;

  bool get gagnee =>
      [for (var f = premiereFondation; f < premiereColonne; f++) piles[f]]
          .every((p) => p.longueur == 13);

  /// Les cartes de [index] jusqu'au dessus peuvent-elles être déplacées ?
  bool peutPrendre(int pile, int index) {
    final p = piles[pile];
    if (pile == pioche || index < p.cachees || index >= p.longueur) {
      return false;
    }
    if (!estColonne(pile)) return index == p.longueur - 1;
    for (var i = index + 1; i < p.longueur; i++) {
      if (!_suit(p.cartes[i - 1], p.cartes[i])) return false;
    }
    return true;
  }

  /// Sur une colonne : une couleur opposée, un rang en dessous.
  static bool _suit(Carte dessous, Carte dessus) =>
      dessous.rouge != dessus.rouge && dessous.rang == dessus.rang + 1;

  bool peutPoser(int de, int index, int vers) {
    if (de == vers || !peutPrendre(de, index)) return false;
    final tete = piles[de].cartes[index];
    final dessus = piles[vers].dessus;
    if (estFondation(vers)) {
      return index == piles[de].longueur - 1 &&
          tete.enseigne.index == vers - premiereFondation &&
          tete.rang == piles[vers].longueur + 1;
    }
    if (!estColonne(vers)) return false;
    return dessus == null ? tete.rang == 13 : _suit(dessus, tete);
  }

  bool poser(int de, int index, int vers) {
    if (!peutPoser(de, index, vers)) return false;
    final source = piles[de];
    final nombre = source.longueur - index;
    piles[vers].cartes.addAll(source.cartes.sublist(index));
    source.cartes.removeRange(index, source.longueur);
    final retourne = !source.vide && source.cachees == source.longueur;
    if (retourne) source.cachees--;
    // Carte montée, posée depuis la pioche, redescendue, retournée.
    final avant = points;
    final gain =
        (estFondation(vers) ? 10 : 0) +
        (de == defausse && estColonne(vers) ? 5 : 0) -
        (estFondation(de) ? 15 : 0) +
        (retourne ? 5 : 0);
    points = max(0, points + gain);
    historique.add(
      Coup(de, vers, nombre, retournee: retourne, points: points - avant),
    );
    return true;
  }

  /// Appui sur la pioche : on tire ; vide, la défausse y retourne.
  bool tirer() {
    final talon = piles[pioche], vues = piles[defausse];
    if (!talon.vide) {
      final n = min(tirage, talon.longueur);
      _passer(talon, vues, n);
      talon.cachees = talon.longueur;
      historique.add(Coup(pioche, defausse, n));
    } else if (!vues.vide) {
      final n = vues.longueur;
      _passer(vues, talon, n);
      talon.cachees = n;
      historique.add(Coup(defausse, pioche, n));
    } else {
      return false;
    }
    return true;
  }

  /// Une carte après l'autre : l'ordre s'inverse.
  static void _passer(Pile de, Pile vers, int n) {
    for (var i = 0; i < n; i++) {
      vers.cartes.add(de.cartes.removeLast());
    }
  }

  /// Où envoyer les cartes touchées : à monter d'abord, puis sur une colonne
  /// occupée, puis sur une colonne libre. Null si aucune place ne convient.
  int? destination(int de, int index) {
    final candidates = [
      for (var f = premiereFondation; f < premiereColonne; f++) f,
      for (var c = premiereColonne; c < nombrePiles; c++)
        if (!piles[c].vide) c,
      for (var c = premiereColonne; c < nombrePiles; c++)
        // Un roi déjà au pied d'une colonne n'a rien à gagner à en changer.
        if (piles[c].vide && !(estColonne(de) && index == 0)) c,
    ];

    for (final vers in candidates) {
      if (peutPoser(de, index, vers)) return vers;
    }
    return null;
  }

  bool annuler() {
    if (historique.isEmpty) return false;
    final coup = historique.removeLast();
    points -= coup.points;
    final de = piles[coup.de], vers = piles[coup.vers];
    if (coup.de == pioche) {
      _passer(vers, de, coup.nombre);
      de.cachees = de.longueur;
    } else if (coup.vers == pioche) {
      _passer(vers, de, coup.nombre);
      vers.cachees = 0;
    } else {
      if (coup.retournee) de.cachees++;
      final debut = vers.longueur - coup.nombre;
      de.cartes.addAll(vers.cartes.sublist(debut));
      vers.cartes.removeRange(debut, vers.longueur);
    }
    return true;
  }

  Map<String, dynamic> enDonnees() => {
    'tirage': tirage,
    'points': points,
    'piles': [
      for (final p in piles) [for (final c in p.cartes) c.id],
    ],
    'cachees': [for (final p in piles) p.cachees],
    'historique': [for (final c in historique) c.enDonnees()],
  };

  /// Partie relue de [enDonnees] ; null si les données sont fausses.
  static PartieSolitaire? depuis(Map<String, dynamic> donnees) {
    try {
      final tirage = donnees['tirage'] as int;
      final listes = [
        for (final l in donnees['piles'] as List) (l as List).cast<int>(),
      ];
      final cachees = (donnees['cachees'] as List).cast<int>();
      final ids = [for (final l in listes) ...l];
      if ((tirage != 1 && tirage != 3) ||
          listes.length != nombrePiles ||
          cachees.length != nombrePiles ||
          ids.length != 52 ||
          ids.toSet().length != 52 ||
          ids.any((i) => i < 0 || i > 51)) {
        return null;
      }
      for (var i = 0; i < nombrePiles; i++) {
        if (cachees[i] < 0 || cachees[i] > listes[i].length) return null;
      }
      return PartieSolitaire._(
        tirage,
        [
          for (var i = 0; i < nombrePiles; i++)
            Pile([for (final id in listes[i]) Carte(id)], cachees[i]),
        ],
        [
          for (final c in donnees['historique'] as List)
            Coup(
              (c as List)[0] as int,
              c[1] as int,
              c[2] as int,
              retournee: c[3] == 1,
              points: c[4] as int,
            ),
        ],
        max(0, donnees['points'] as int? ?? 0),
      );
    } on TypeError {
      return null;
    } on RangeError {
      return null;
    }
  }
}
