import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/jeux/solitaire/regles.dart';

import 'solitaire_outils.dart';

const _p = PartieSolitaire.pioche, _d = PartieSolitaire.defausse;
const _coeur = 2, _pique = 3;
const _c1 = 6, _c2 = 7, _c3 = 8;

String _etat(PartieSolitaire p) {
  final d = p.enDonnees()..remove('historique');
  return jsonEncode(d);
}

void main() {
  test('distribution', () {
    final p = PartieSolitaire(3, Random(1));
    for (var i = 0; i < 7; i++) {
      expect(p.piles[_c1 + i].longueur, i + 1);
      expect(p.piles[_c1 + i].cachees, i);
    }
    expect(p.piles[_p].longueur, 24);
    expect({for (final pile in p.piles) ...pile.cartes}.length, 52);
    expect(p.gagnee, isFalse);
  });

  for (final tirage in [1, 3]) {
    test('tirage de $tirage, retour de la défausse et annulation', () {
      final p = PartieSolitaire(tirage, Random(2));
      final avant = _etat(p);
      final dessus = p.piles[_p].cartes.reversed.take(tirage).toList();
      expect(p.tirer(), isTrue);
      expect(p.piles[_d].cartes, dessus);
      expect(p.piles[_p].longueur, 24 - tirage);
      expect(p.peutPrendre(_d, tirage - 1), isTrue);
      if (tirage == 3) expect(p.peutPrendre(_d, 1), isFalse);
      while (!p.piles[_p].vide) {
        p.tirer();
      }
      expect(p.tirer(), isTrue);
      expect(p.piles[_p].longueur, 24);
      expect(p.piles[_d].vide, isTrue);
      p.tirer();
      expect(p.piles[_d].cartes, dessus, reason: 'même ordre au second tour');
      while (p.annuler()) {}
      expect(_etat(p), avant);
    });
  }

  test('coups permis et interdits', () {
    final p = monter({
      _c1: ['8♠'],
      _c2: ['7♥'],
      _c3: ['7♣'],
      9: ['6♥'],
      _d: ['A♥'],
    });
    expect(p.poser(_c3, 0, _c1), isFalse, reason: 'même couleur');
    expect(p.poser(9, 0, _c1), isFalse, reason: 'rang sauté');
    expect(p.poser(_d, 0, _pique), isFalse, reason: 'autre enseigne');
    expect(p.poser(_d, 0, _c1), isFalse);
    expect(p.poser(_c2, 0, _d), isFalse);
    expect(p.coups, 0);
    expect(p.poser(_d, 0, _coeur), isTrue);
    expect(p.poser(_c2, 0, _c1), isTrue);
    expect(p.coups, 2);
  });

  test('une suite se déplace, la carte découverte se retourne', () {
    final p = monter(
      {
        _c1: ['2♣', '7♥', '6♠'],
        _c2: ['8♣'],
      },
      cachees: {_c1: 1},
    );
    final avant = _etat(p);
    expect(p.peutPrendre(_c1, 0), isFalse, reason: 'carte cachée');
    expect(p.poser(_c1, 1, _c2), isTrue);
    expect(p.piles[_c2].cartes, [c('8♣'), c('7♥'), c('6♠')]);
    expect(p.piles[_c1].cachees, 0);
    expect(p.historique.last.retournee, isTrue);
    expect(p.annuler(), isTrue);
    expect(_etat(p), avant);
    expect(p.annuler(), isFalse);
  });

  test('colonne libre : un roi seulement', () {
    final p = monter({
      _c1: ['D♥'],
      _c2: ['R♠', 'D♦'],
    });
    expect(p.poser(_c1, 0, _c3), isFalse);
    expect(p.destination(_c2, 0), isNull, reason: 'inutile de changer');
    expect(p.poser(_c2, 0, _c3), isTrue);
  });

  test("destination d'un appui : à monter d'abord", () {
    final p = monter({
      _coeur: ['A♥'],
      _c1: ['3♠'],
      _c2: ['2♥'],
    });
    expect(p.destination(_c2, 0), _coeur);
    p.poser(_c2, 0, _coeur);
    expect(p.destination(_coeur, 1), _c1, reason: 'une carte peut redescendre');
  });

  test('victoire quand les quatre couleurs sont montées', () {
    final p = monter({
      2: suite('♥'),
      3: suite('♠'),
      4: suite('♦'),
      5: suite('♣', 12),
      _c1: ['R♣'],
    });
    expect(p.gagnee, isFalse);
    expect(p.poser(_c1, 0, 5), isTrue);
    expect(p.gagnee, isTrue);
  });

  test('la partie se garde et se relit, annulation comprise', () {
    final p = PartieSolitaire(3, Random(3))
      ..tirer()
      ..tirer();
    final relue = PartieSolitaire.depuis(
      jsonDecode(jsonEncode(p.enDonnees())) as Map<String, dynamic>,
    )!;
    expect(jsonEncode(relue.enDonnees()), jsonEncode(p.enDonnees()));
    expect(relue.annuler(), isTrue);
    expect(PartieSolitaire.depuis({'tirage': 3}), isNull);
    expect(PartieSolitaire.depuis(p.enDonnees()..['cachees'] = [0]), isNull);
  });
}
