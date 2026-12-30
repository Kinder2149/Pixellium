/// Règles du Démineur, sans écran.
library;

import 'dart:math';

enum Niveau {
  debutant('Débutant', 9, 9, 10),
  intermediaire('Intermédiaire', 16, 16, 40),
  expert('Expert', 16, 30, 99);

  const Niveau(this.nom, this.largeur, this.hauteur, this.mines);

  final String nom;
  final int largeur, hauteur, mines;

  int get cases => largeur * hauteur;
}

enum Etat { neuve, enCours, gagnee, perdue }

/// Les cases sont numérotées ligne par ligne, de 0 à [Niveau.cases] - 1.
class PartieDemineur {
  PartieDemineur(this.niveau, [Random? hasard]) : _hasard = hasard ?? Random();

  final Niveau niveau;
  final Random _hasard;

  final mines = <int>{};
  final ouvertes = <int>{};
  final drapeaux = <int>{};

  /// La mine sur laquelle la partie s'est perdue.
  int? explosee;

  var etat = Etat.neuve;

  /// Ce qu'il faut garder d'une partie commencée pour la reprendre.
  Map<String, dynamic> enDonnees() => {
    'niveau': niveau.name,
    'mines': mines.toList(),
    'ouvertes': ouvertes.toList(),
    'drapeaux': drapeaux.toList(),
  };

  /// Partie en cours relue de [enDonnees] ; null si les données sont fausses.
  static PartieDemineur? depuis(Map<String, dynamic> donnees) {
    final niveau = Niveau.values.asNameMap()[donnees['niveau']];
    if (niveau == null) return null;
    Iterable<int>? cases(String nom) {
      final liste = donnees[nom];
      if (liste is! List) return null;
      final valables = liste.every(
        (i) => i is int && i >= 0 && i < niveau.cases,
      );
      return valables ? liste.cast<int>() : null;
    }

    final mines = cases('mines'),
        ouvertes = cases('ouvertes'),
        drapeaux = cases('drapeaux');
    if (mines == null || ouvertes == null || drapeaux == null) return null;
    return PartieDemineur(niveau)
      ..mines.addAll(mines)
      ..ouvertes.addAll(ouvertes)
      ..drapeaux.addAll(drapeaux)
      ..etat = Etat.enCours;
  }

  bool get finie => etat == Etat.gagnee || etat == Etat.perdue;

  int get minesRestantes => niveau.mines - drapeaux.length;

  Iterable<int> voisines(int i) sync* {
    final x = i % niveau.largeur, y = i ~/ niveau.largeur;
    for (var b = max(0, y - 1); b <= min(niveau.hauteur - 1, y + 1); b++) {
      for (var a = max(0, x - 1); a <= min(niveau.largeur - 1, x + 1); a++) {
        if (a != x || b != y) yield b * niveau.largeur + a;
      }
    }
  }

  /// Nombre de mines autour de la case.
  int autour(int i) => voisines(i).where(mines.contains).length;

  /// Ouvre la case ; rend vrai si quelque chose a changé.
  bool ouvrir(int i) {
    if (finie || drapeaux.contains(i) || ouvertes.contains(i)) return false;
    if (etat == Etat.neuve) {
      _poserMines(i);
      etat = Etat.enCours;
    }
    if (mines.contains(i)) {
      explosee = i;
      etat = Etat.perdue;
      return true;
    }
    // Ouverture en cascade autour des cases sans mine voisine.
    final pile = [i];
    while (pile.isNotEmpty) {
      final c = pile.removeLast();
      if (drapeaux.contains(c) || !ouvertes.add(c)) continue;
      if (autour(c) == 0) pile.addAll(voisines(c));
    }
    if (ouvertes.length == niveau.cases - niveau.mines) {
      etat = Etat.gagnee;
      drapeaux.addAll(mines);
    }
    return true;
  }

  /// Pose ou retire un drapeau ; rend vrai si quelque chose a changé.
  bool basculerDrapeau(int i) {
    if (finie || ouvertes.contains(i)) return false;
    if (!drapeaux.remove(i)) drapeaux.add(i);
    return true;
  }

  /// Les mines sont tirées au premier coup, loin de la case choisie : elle
  /// n'est jamais une mine et ouvre toujours une zone.
  void _poserMines(int depart) {
    final interdites = {depart, ...voisines(depart)};
    final libres = [
      for (var i = 0; i < niveau.cases; i++)
        if (!interdites.contains(i)) i,
    ]..shuffle(_hasard);
    mines.addAll(libres.take(niveau.mines));
  }
}
