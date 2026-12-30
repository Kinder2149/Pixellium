// Captures pour comparer aux maquettes : build/captures.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pixelium/donnees/depot_statistiques.dart';
import 'package:pixelium/jeux/demineur/regles.dart';

import 'demineur_outils.dart';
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
