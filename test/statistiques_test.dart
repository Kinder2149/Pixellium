import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/donnees/depot_statistiques.dart';
import 'package:pixelium/jeux/demineur/regles.dart';

import 'demineur_outils.dart';
import 'outils.dart';

/// Valeur affichée en face du libellé, pour un jeu.
String _valeur(WidgetTester t, String jeu, String libelle) {
  final ligne = find.ancestor(
    of: find.descendant(
      of: find.byKey(Key('stats_$jeu')),
      matching: find.text(libelle),
    ),
    matching: find.byType(Wrap),
  );
  final textes = find.descendant(of: ligne, matching: find.byType(Text));
  return t.widgetList<Text>(textes).last.data!;
}

/// Relance l'app sans vider le stockage, puis ouvre les statistiques.
Future<void> _statistiques(WidgetTester t) async {
  await ouvrir(t, neuf: false);
  await t.tap(find.bySemanticsLabel('Statistiques'));
  await t.pumpAndSettle();
}

void _attendu(WidgetTester t, int jouees, int gagnees, String part) {
  expect(_valeur(t, 'demineur', 'Jouées'), '$jouees');
  expect(_valeur(t, 'demineur', 'Gagnées'), '$gagnees');
  expect(
    find.descendant(
      of: find.byKey(const Key('stats_demineur')),
      matching: mot(part),
    ),
    findsOneWidget,
  );
}

/// Depuis l'accueil relancé, reprend la partie en attente.
Future<void> _reprendre(WidgetTester t) async {
  await ouvrir(t, neuf: false);
  await t.tap(mot('DÉMINEUR'));
  await t.pumpAndSettle();
  await t.tap(mot('REPRENDRE'));
  await t.pumpAndSettle();
}

Future<void> _commencer(WidgetTester t) async {
  await ouvrirNiveaux(t);
  await choisir(t, Niveau.debutant);
  await appuyer(t, 40);
}

Future<void> _perdre(WidgetTester t) => appuyer(t, partie(t).mines.first);

Future<void> _visage(WidgetTester t) async {
  await t.tap(find.bySemanticsLabel('Nouvelle partie'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('au départ : zéro partout, Solitaire compris', (t) async {
    await ouvrir(t);
    await t.tap(find.bySemanticsLabel('Statistiques'));
    await t.pumpAndSettle();
    _attendu(t, 0, 0, '0%');
    expect(_valeur(t, 'solitaire', 'Jouées'), '0');
    expect(_valeur(t, 'solitaire', 'Gagnées'), '0');
    for (final niveau in Niveau.values) {
      expect(_valeur(t, 'demineur', 'Record ${niveau.nom}'), 'aucun');
    }
  });

  testWidgets('des drapeaux seuls ne comptent pas', (t) async {
    await ouvrirNiveaux(t);
    await choisir(t, Niveau.debutant);
    await appuyerLong(t, 0);
    await _statistiques(t);
    _attendu(t, 0, 0, '0%');
  });

  testWidgets('comptée dès le premier coup, une seule fois après reprise', (
    t,
  ) async {
    await _commencer(t);
    await _statistiques(t);
    _attendu(t, 1, 0, '0%');
    await _reprendre(t);
    await _perdre(t);
    await _statistiques(t);
    _attendu(t, 1, 0, '0%');
  });

  testWidgets('victoires, pourcentage et meilleur temps gardés', (t) async {
    await _commencer(t);
    await t.pump(const Duration(seconds: 72));
    await gagner(t);
    // Quitter l'écran d'une partie finie ne la recompte pas.
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await choisir(t, Niveau.debutant);
    await appuyer(t, 40);
    await t.pump(const Duration(seconds: 90));
    await gagner(t);
    await _visage(t);
    await appuyer(t, 40);
    await _perdre(t);
    await _statistiques(t);
    _attendu(t, 3, 2, '67%');
    expect(_valeur(t, 'demineur', 'Record Débutant'), '01:12');
    expect(_valeur(t, 'demineur', 'Record Expert'), 'aucun');
  });

  testWidgets('abandon par le départ : une défaite, une seule', (t) async {
    await _commencer(t);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await choisir(t, Niveau.expert);
    await t.tap(find.text('Nouvelle partie').last);
    await t.pumpAndSettle();
    await _statistiques(t);
    _attendu(t, 1, 0, '0%');
  });

  testWidgets('abandon par le visage, puis victoire : 2 jouées, 1 gagnée', (
    t,
  ) async {
    await _commencer(t);
    await _visage(t);
    await t.tap(find.text('Nouvelle partie'));
    await t.pumpAndSettle();
    await appuyer(t, 40);
    await gagner(t);
    await _statistiques(t);
    _attendu(t, 2, 1, '50%');
  });

  testWidgets('tient sur 320x568, texte agrandi', (t) async {
    for (final texte in const [1.0, 2.0]) {
      await ouvrir(t, taille: const Size(320, 568), texte: texte);
      await t.tap(find.bySemanticsLabel('Statistiques'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.ensureVisible(find.text('Record Expert'));
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('une fin signalée deux fois ne compte qu\'une fois', (t) async {
    await ouvrir(t);
    const depot = DepotStatistiques();
    await t.runAsync(() async {
      await Future.wait([
        depot.commencer('demineur', 7),
        depot.commencer('demineur', 7),
        depot.terminer('demineur', 7, gagnee: true),
        depot.terminer('demineur', 7, gagnee: false),
      ]);
      // App tuée avant l'effacement, partie rejouée.
      await depot.commencer('demineur', 7);
      await depot.terminer('demineur', 7, gagnee: true);
      final s = await depot.lire('demineur');
      expect((s.jouees, s.gagnees), (1, 1));
    });
  });
}
