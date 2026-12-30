import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/jeux/demineur/ecran_demineur.dart';
import 'package:pixelium/jeux/demineur/regles.dart';

import 'outils.dart';

Future<void> ouvrirNiveaux(
  WidgetTester t, {
  Size taille = const Size(360, 740),
  double texte = 1,
}) async {
  await ouvrir(t, taille: taille, texte: texte);
  await t.ensureVisible(mot('DÉMINEUR'));
  await t.pump();
  await t.tap(mot('DÉMINEUR'));
  await t.pumpAndSettle();
}

Future<void> choisir(WidgetTester t, Niveau niveau) async {
  await t.ensureVisible(find.text(niveau.nom));
  await t.pump();
  await t.tap(find.text(niveau.nom));
  await t.pumpAndSettle();
}

final grille = find.byKey(const Key('grille'));

PartieDemineur partie(WidgetTester t) =>
    (t.widget<CustomPaint>(grille).painter! as PeintreGrille).partie;

/// Point de l'écran au centre de la case, zoom et glissement compris.
Offset centre(WidgetTester t, int i) {
  final boite = t.renderObject<RenderBox>(grille);
  final niveau = partie(t).niveau;
  final cote = boite.size.width / niveau.largeur;
  return boite.localToGlobal(
    Offset((i % niveau.largeur + .5) * cote, (i ~/ niveau.largeur + .5) * cote),
  );
}

Future<void> appuyer(WidgetTester t, int i) async {
  await t.tapAt(centre(t, i));
  await t.pump();
}

Future<void> appuyerLong(WidgetTester t, int i) async {
  await t.longPressAt(centre(t, i));
  await t.pump();
}

/// Ouvre toutes les cases sans mine encore fermées.
Future<void> gagner(WidgetTester t) async {
  final p = partie(t);
  for (var i = 0; i < p.niveau.cases; i++) {
    if (p.mines.contains(i) || p.ouvertes.contains(i)) continue;
    if (p.drapeaux.contains(i)) await appuyerLong(t, i);
    await appuyer(t, i);
  }
}
