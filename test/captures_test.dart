// Captures pour comparer aux maquettes : build/captures.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pixelium/donnees/depot_statistiques.dart';
import 'package:pixelium/jeux/demineur/regles.dart';
import 'package:pixelium/jeux/solitaire/ecran_solitaire.dart';

import 'demineur_outils.dart';
import 'solitaire_outils.dart';
import 'outils.dart';

void main() {
  for (final (nom, mode) in [
    ('sombre', Brightness.dark),
    ('clair', Brightness.light),
  ]) {
    testWidgets('captures $nom', (t) async {
      await chargerPolices(t);
      await ouvrir(t, mode: mode);
      await capturer(t, 'accueil_$nom');
      await t.tap(find.bySemanticsLabel('Paramètres'));
      await t.pumpAndSettle();
      await capturer(t, 'parametres_$nom');
      await t.tap(find.text('Mentions légales'));
      await t.pumpAndSettle();
      await capturer(t, 'mentions_$nom');
    });
  }

  for (final (nom, mode, taille) in [
    ('sombre', Brightness.dark, const Size(360, 740)),
    ('clair', Brightness.light, const Size(360, 740)),
    ('petit', Brightness.light, const Size(320, 568)),
  ]) {
    testWidgets('captures des statistiques $nom', (t) async {
      await chargerPolices(t);
      await ouvrir(t, mode: mode, taille: taille);
      const depot = DepotStatistiques();
      for (var i = 0; i < 25; i++) {
        await depot.terminer(
          'demineur',
          i + 1,
          gagnee: i < 12,
          niveau: i.isEven ? 'debutant' : 'intermediaire',
          duree: Duration(seconds: i.isEven ? 72 : 278),
        );
      }
      await t.tap(find.bySemanticsLabel('Statistiques'));
      await t.pumpAndSettle();
      await capturer(t, 'statistiques_$nom');
    });
  }

  for (final (nom, taille) in [
    ('', const Size(360, 740)),
    ('_petit', const Size(320, 568)),
  ]) {
    testWidgets('captures du Solitaire$nom', (t) async {
      await chargerPolices(t);
      await ouvrir(t, taille: taille);
      Future<void> montrer(String image, Widget ecran) async {
        t
            .state<NavigatorState>(find.byType(Navigator))
            .push(PageRouteBuilder<void>(pageBuilder: (_, _, _) => ecran));
        await t.pumpAndSettle();
        await capturer(t, image);
      }

      await montrer('solitaire_debut$nom', const EcranSolitaire(3));
      // La disposition de la maquette.
      final partie = monter(
        {
          1: ['3♣', 'V♦', '8♥'],
          2: ['A♥', '2♥'],
          3: ['A♠'],
          6: ['R♠', 'D♦', 'V♣'],
          7: ['10♠', '9♣'],
          8: ['A♦', '2♦', '8♠', '7♦'],
          9: ['3♦', '4♦', '5♦', '10♣'],
          10: ['6♦', '7♠', '9♦', '10♦', '6♣', '5♥'],
          11: ['2♣', '4♣', '5♣', '7♣', '8♣', 'D♠'],
          12: ['9♠', 'V♠', 'R♥', 'D♥', '4♥'],
        },
        cachees: {8: 2, 9: 3, 10: 4, 11: 5, 12: 4},
        tirage: 3,
        points: 85,
        coups: 31,
      );
      await montrer(
        'solitaire_en_cours$nom',
        EcranSolitaire(3, reprise: partie, duree: const Duration(seconds: 207)),
      );
      final gagnee = monter({
        2: suite('♥'),
        3: suite('♠'),
        4: suite('♦'),
        5: suite('♣'),
      });
      t
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => EcranSolitaire(1, reprise: gagnee),
            ),
          );
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 2200));
      await capturer(t, 'solitaire_cascade$nom');
      await t.pumpAndSettle();
      await capturer(t, 'solitaire_gagnee$nom');
    });
  }

  testWidgets('captures du Démineur', (t) async {
    await chargerPolices(t);
    await ouvrirNiveaux(t);
    await capturer(t, 'demineur_niveaux');
    await choisir(t, Niveau.debutant);
    await appuyer(t, 40);
    final p = partie(t);
    final aMarquer = p.mines.where(
      (m) => p.voisines(m).where(p.ouvertes.contains).length > 1,
    );
    for (final m in aMarquer.take(3).toList()) {
      await appuyerLong(t, m);
    }
    await t.pump(const Duration(seconds: 41));
    await capturer(t, 'demineur_en_cours');
    await gagner(t);
    await capturer(t, 'demineur_gagnee');
    await t.tap(find.bySemanticsLabel('Nouvelle partie'));
    await t.pump();
    await appuyer(t, 40);
    final q = partie(t);
    await appuyerLong(
      t,
      List.generate(
        81,
        (i) => i,
      ).firstWhere((i) => !q.mines.contains(i) && !q.ouvertes.contains(i)),
    );
    await appuyer(t, q.mines.first);
    await capturer(t, 'demineur_perdue');
  });

  for (final (nom, mode, taille) in [
    ('sombre', Brightness.dark, const Size(360, 740)),
    ('clair', Brightness.light, const Size(360, 740)),
    ('petit', Brightness.dark, const Size(320, 568)),
  ]) {
    testWidgets('captures du départ $nom', (t) async {
      await chargerPolices(t);
      await ouvrir(t, mode: mode, taille: taille);
      await t.tap(mot('DÉMINEUR'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 350));
      await capturer(t, 'depart_chargement_$nom');
      await t.pumpAndSettle();
      await choisir(t, Niveau.debutant);
      await appuyer(t, 40);
      await t.pump(const Duration(seconds: 161));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await capturer(t, 'depart_reprendre_$nom');
      await choisir(t, Niveau.expert);
      await capturer(t, 'depart_avertissement_$nom');
    });
  }

  for (final (nom, taille) in [
    ('expert', const Size(360, 740)),
    ('expert_petit', const Size(320, 568)),
  ]) {
    testWidgets('capture $nom', (t) async {
      await ouvrirNiveaux(t, taille: taille);
      await choisir(t, Niveau.expert);
      await appuyer(t, 100);
      await t.pump(const Duration(seconds: 187));
      await capturer(t, 'demineur_$nom');
    });
  }
}
