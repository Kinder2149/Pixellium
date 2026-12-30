// Captures pour comparer aux maquettes : build/captures.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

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
