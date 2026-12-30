import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/jeux/demineur/regles.dart';

import 'demineur_outils.dart';
import 'outils.dart';

/// Case fermée qui n'est pas une mine, ou qui en est une.
int fermee(WidgetTester t, {bool mine = false}) {
  final p = partie(t);
  return List.generate(
    p.niveau.cases,
    (i) => i,
  ).firstWhere((i) => !p.ouvertes.contains(i) && p.mines.contains(i) == mine);
}

double echelle(WidgetTester t) {
  final boite = t.renderObject<RenderBox>(grille);
  return boite.getTransformTo(null).storage[0];
}

void main() {
  for (final niveau in Niveau.values) {
    testWidgets('${niveau.nom} : grille et mines au départ', (t) async {
      await ouvrirNiveaux(t);
      await choisir(t, niveau);
      expect(partie(t).niveau, niveau);
      expect(mot(niveau.mines.toString().padLeft(3, '0')), findsOneWidget);
      expect(mot('000'), findsOneWidget);
    });
  }

  testWidgets('appui : ouvre ; appui long : drapeau et compteur', (t) async {
    await ouvrirNiveaux(t);
    await choisir(t, Niveau.debutant);
    await appuyer(t, 40);
    expect(partie(t).ouvertes, contains(40));
    final i = fermee(t);
    await appuyerLong(t, i);
    expect(partie(t).drapeaux, {i});
    expect(mot('009'), findsOneWidget);
    await appuyer(t, i);
    expect(partie(t).ouvertes, isNot(contains(i)));
    await appuyerLong(t, i);
    expect(partie(t).drapeaux, isEmpty);
    expect(mot('010'), findsOneWidget);
  });

  testWidgets("le temps court et s'arrête en arrière-plan", (t) async {
    await ouvrirNiveaux(t);
    await choisir(t, Niveau.debutant);
    await t.pump(const Duration(seconds: 3));
    expect(mot('000'), findsOneWidget, reason: 'pas avant le premier coup');
    await appuyer(t, 40);
    await t.pump(const Duration(seconds: 5));
    expect(mot('005'), findsOneWidget);
    for (final etat in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      t.binding.handleAppLifecycleStateChanged(etat);
    }
    await t.pump(const Duration(seconds: 60));
    for (final etat in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(etat);
    }
    await t.pump();
    expect(mot('005'), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    expect(mot('007'), findsOneWidget);
  });

  testWidgets('partie gagnée : temps figé, compteur à zéro', (t) async {
    await ouvrirNiveaux(t);
    await choisir(t, Niveau.debutant);
    await appuyer(t, 40);
    await t.pump(const Duration(seconds: 4));
    await gagner(t);
    expect(partie(t).etat, Etat.gagnee);
    expect(mot('000'), findsOneWidget);
    await t.pump(const Duration(seconds: 10));
    expect(mot('004'), findsOneWidget);
  });

  testWidgets('partie perdue, puis le visage recommence', (t) async {
    await ouvrirNiveaux(t);
    await choisir(t, Niveau.debutant);
    await appuyer(t, 40);
    await t.pump(const Duration(seconds: 4));
    await appuyer(t, fermee(t, mine: true));
    expect(partie(t).etat, Etat.perdue);
    await t.pump(const Duration(seconds: 10));
    expect(mot('004'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Nouvelle partie'));
    await t.pump();
    expect(partie(t).etat, Etat.neuve);
    expect(mot('000'), findsOneWidget);
    expect(mot('010'), findsOneWidget);
  });

  testWidgets('glisser la grille n’ouvre rien', (t) async {
    await ouvrirNiveaux(t, taille: const Size(320, 568));
    await choisir(t, Niveau.expert);
    final avant = centre(t, 200);
    await t.dragFrom(avant, const Offset(0, -120));
    await t.pumpAndSettle();
    expect(centre(t, 200).dy, lessThan(avant.dy), reason: 'la grille glisse');
    expect(partie(t).ouvertes, isEmpty);
    expect(partie(t).drapeaux, isEmpty);
    // Petit glissement, sous le seuil du déplacement.
    await t.dragFrom(centre(t, 200), const Offset(0, 25));
    await t.pumpAndSettle();
    expect(partie(t).ouvertes, isEmpty);
  });

  testWidgets('toucher une grille encore en mouvement n’ouvre rien', (t) async {
    await ouvrirNiveaux(t, taille: const Size(320, 568));
    await choisir(t, Niveau.expert);
    await t.flingFrom(centre(t, 200), const Offset(0, -80), 1500);
    await t.pump(const Duration(milliseconds: 16));
    final doigt = await t.startGesture(centre(t, 200));
    await t.pump(const Duration(milliseconds: 80));
    await doigt.up();
    await t.pumpAndSettle();
    expect(partie(t).ouvertes, isEmpty);
  });

  testWidgets('deux doigts agrandissent sans ouvrir', (t) async {
    await ouvrirNiveaux(t);
    await choisir(t, Niveau.expert);
    final milieu = centre(t, 232);
    final a = await t.startGesture(milieu - const Offset(30, 0), pointer: 1);
    final b = await t.startGesture(milieu + const Offset(30, 0), pointer: 2);
    for (var n = 0; n < 8; n++) {
      await a.moveBy(const Offset(-10, 0));
      await b.moveBy(const Offset(10, 0));
      await t.pump(const Duration(milliseconds: 20));
    }
    await a.up();
    await b.up();
    await t.pumpAndSettle();
    expect(echelle(t), greaterThan(1.5));
    expect(partie(t).ouvertes, isEmpty);
    expect(partie(t).drapeaux, isEmpty);
    // Un appui franc ouvre toujours la bonne case, agrandie.
    await appuyer(t, 232);
    expect(partie(t).ouvertes, contains(232));
  });

  testWidgets('deux doigts posés sans bouger n’ouvrent rien', (t) async {
    await ouvrirNiveaux(t);
    await choisir(t, Niveau.debutant);
    final a = await t.startGesture(centre(t, 30), pointer: 1);
    final b = await t.startGesture(centre(t, 50), pointer: 2);
    await t.pump(const Duration(milliseconds: 100));
    await a.up();
    await b.up();
    await t.pumpAndSettle();
    expect(partie(t).ouvertes, isEmpty);
  });

  for (final niveau in Niveau.values) {
    testWidgets('${niveau.nom} : pas de débordement sur 320x568', (t) async {
      for (final texte in const [1.0, 2.0]) {
        await ouvrirNiveaux(t, taille: const Size(320, 568), texte: texte);
        expect(t.takeException(), isNull);
        await choisir(t, niveau);
        expect(t.takeException(), isNull);
        final cadre = t.getRect(grille);
        expect(cadre.left, greaterThanOrEqualTo(0));
        expect(cadre.right, lessThanOrEqualTo(320));
        for (final f in [
          mot('000'),
          find.bySemanticsLabel('Nouvelle partie'),
        ]) {
          expect(t.getRect(f).left, greaterThanOrEqualTo(0));
          expect(t.getRect(f).right, lessThanOrEqualTo(320));
        }
      }
    });
  }
}
