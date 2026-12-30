import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/jeux/demineur/regles.dart';

PartieDemineur avecMines(Set<int> mines) => PartieDemineur(Niveau.debutant)
  ..mines.addAll(mines)
  ..etat = Etat.enCours;

void main() {
  test('les trois niveaux', () {
    expect(
      [for (final n in Niveau.values) (n.largeur, n.hauteur, n.mines)],
      [(9, 9, 10), (16, 16, 40), (16, 30, 99)],
    );
  });

  test("la première case n'est jamais une mine, et ouvre une zone", () {
    for (final niveau in Niveau.values) {
      for (var graine = 0; graine < 200; graine++) {
        final hasard = Random(graine);
        final depart = hasard.nextInt(niveau.cases);
        final p = PartieDemineur(niveau, hasard)..ouvrir(depart);
        expect(p.mines.length, niveau.mines);
        expect(p.mines.contains(depart), isFalse);
        expect(p.autour(depart), 0);
        expect(p.etat, isNot(Etat.perdue));
      }
    }
  });

  test('les voisines ne passent pas d’un bord à l’autre', () {
    final p = PartieDemineur(Niveau.debutant);
    expect(p.voisines(0).toSet(), {1, 9, 10});
    expect(p.voisines(8).toSet(), {7, 16, 17});
    expect(p.voisines(40).length, 8);
  });

  test("l'ouverture en cascade s'arrête aux chiffres et aux drapeaux", () {
    // Un mur de mines sur la ligne 4.
    final p = avecMines({for (var x = 0; x < 9; x++) 36 + x});
    p.basculerDrapeau(5);
    expect(p.ouvrir(0), isTrue);
    expect(p.ouvertes, {for (var i = 0; i < 36; i++) i}..remove(5));
    expect(p.autour(27), 2);
    expect(p.etat, Etat.enCours);
  });

  test('victoire : toutes les cases sans mine ouvertes', () {
    final p = avecMines({for (var i = 0; i < 10; i++) i});
    for (var i = 10; i < 81; i++) {
      p.ouvrir(i);
    }
    expect(p.etat, Etat.gagnee);
    expect(p.minesRestantes, 0);
    expect(p.basculerDrapeau(0), isFalse);
    expect(p.ouvrir(0), isFalse);
  });

  test('défaite : une mine ouverte', () {
    final p = avecMines({3});
    expect(p.ouvrir(3), isTrue);
    expect(p.etat, Etat.perdue);
    expect(p.explosee, 3);
    expect(p.ouvrir(0), isFalse);
    expect(p.basculerDrapeau(0), isFalse);
  });

  test('un drapeau protège la case et compte dans les mines restantes', () {
    final p = avecMines({3});
    p.basculerDrapeau(3);
    expect(p.minesRestantes, 9);
    expect(p.ouvrir(3), isFalse);
    expect(p.etat, Etat.enCours);
    p.basculerDrapeau(3);
    expect(p.minesRestantes, 10);
  });
}
