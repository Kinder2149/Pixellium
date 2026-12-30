import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/donnees/depot_statistiques.dart';
import 'package:pixelium/jeux/solitaire/cascade.dart';
import 'package:pixelium/jeux/solitaire/ecran_solitaire.dart';
import 'package:pixelium/jeux/solitaire/regles.dart';

import 'outils.dart';
import 'solitaire_outils.dart';

const _d = PartieSolitaire.defausse;
const _coeur = 2;
const _c1 = 6, _c2 = 7, _c3 = 8;

/// À un coup de la victoire : le roi de trèfle attend sur la colonne 1.
PartieSolitaire _presque({int tirage = 1, int points = 100}) => monter(
  {
    2: suite('♥'),
    3: suite('♠'),
    4: suite('♦'),
    5: suite('♣', 12),
    _c1: ['R♣'],
  },
  tirage: tirage,
  points: points,
);

Future<void> _ouvrirDepart(WidgetTester t, {bool neuf = true}) async {
  await ouvrir(t, neuf: neuf);
  await t.tap(mot('SOLITAIRE'));
  await t.pumpAndSettle();
}

Future<void> _pousser(WidgetTester t, PartieSolitaire p) async {
  t
      .state<NavigatorState>(find.byType(Navigator))
      .push(
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => EcranSolitaire(p.tirage, reprise: p),
        ),
      );
  await t.pump();
  await t.pump();
}

Future<void> _tirer(WidgetTester t) async {
  await t.tapAt(t.getCenter(find.byKey(const ValueKey('place_0'))));
  await t.pumpAndSettle();
}

Future<void> _monterLeRoi(WidgetTester t) async {
  await t.tap(find.byKey(ValueKey('carte_${c('R♣').id}')));
  await t.pump();
}

// Sans runAsync : la file des statistiques vit dans le temps simulé.
Future<Statistiques> _stats(WidgetTester t) async {
  final lecture = const DepotStatistiques().lire(EcranSolitaire.jeu);
  await t.pump();
  return lecture;
}

Future<void> _retour(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
}

void main() {
  test('barème, plancher à zéro et annulation', () {
    final p = monter(
      {
        _c1: ['9♣', '7♥'],
        _c2: ['8♠'],
        _c3: ['2♥'],
        _d: ['A♥', '6♠'],
      },
      cachees: {_c1: 1},
    );
    expect(p.poser(_d, 1, _c1), isTrue);
    expect(p.points, 5, reason: 'depuis la pioche');
    expect(p.poser(_d, 0, _coeur), isTrue);
    expect(p.points, 15, reason: 'montée');
    expect(p.poser(_c3, 0, _coeur), isTrue);
    expect(p.points, 25);
    expect(p.poser(_c1, 1, _c2), isTrue);
    expect(p.points, 30, reason: 'carte retournée');
    expect(p.annuler(), isTrue);
    expect(p.points, 25);
    final relue = PartieSolitaire.depuis(
      jsonDecode(jsonEncode(p.enDonnees())) as Map<String, dynamic>,
    )!;
    expect(relue.points, 25);
    while (relue.annuler()) {}
    expect(relue.points, 0);

    // Redescendre : -15, sans passer sous zéro ; l'annulation rend le juste.
    for (final (avant, apres) in [(40, 25), (10, 0)]) {
      final q = monter({
        _coeur: ['A♥', '2♥'],
        _c1: ['3♠'],
      }, points: avant);
      expect(q.poser(_coeur, 1, _c1), isTrue);
      expect(q.points, apres);
      q.annuler();
      expect(q.points, avant);
    }
  });

  testWidgets('reprise : même partie, même réglage, temps arrêté', (t) async {
    await _ouvrirDepart(t);
    await t.tap(find.text('Distribuer'));
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 20));
    expect(mot('00:00'), findsOneWidget, reason: 'rien avant le premier coup');
    await _tirer(t);
    await t.pump(const Duration(seconds: 41));
    await _retour(t);
    expect(find.text('3 cartes, 00:41, 0 points'), findsOneWidget);

    // Le réglage change : la partie gardée reste à 3 cartes.
    await ouvrir(t, neuf: false);
    await t.tap(find.bySemanticsLabel('Paramètres'));
    await t.pumpAndSettle();
    await t.tap(find.text('1 carte'));
    await t.pumpAndSettle();
    await t.pump(const Duration(minutes: 5));
    await _ouvrirDepart(t, neuf: false);
    expect(find.text('3 cartes, 00:41, 0 points'), findsOneWidget);
    await t.tap(mot('REPRENDRE'));
    await t.pumpAndSettle();
    expect(mot('00:41'), findsOneWidget);
    expect(mot('1'), findsOneWidget, reason: 'un coup');
    expect(t.widget<EcranSolitaire>(find.byType(EcranSolitaire)).tirage, 3);

    // Tout annulé : la partie commencée attend toujours, comptée une fois.
    await t.tap(find.text('Annuler'));
    await t.pumpAndSettle();
    await _retour(t);
    expect(mot('REPRENDRE'), findsOneWidget);
    expect((await _stats(t)).jouees, 1);
  });

  testWidgets('abandon : défaite après avertissement', (t) async {
    await _ouvrirDepart(t);
    await t.tap(find.text('Distribuer'));
    await t.pumpAndSettle();
    await _tirer(t);
    await _retour(t);
    await t.tap(find.text('Distribuer'));
    await t.pumpAndSettle();
    expect(find.textContaining('comme une défaite'), findsOneWidget);
    await t.tap(find.text('Nouvelle partie').last);
    await t.pumpAndSettle();
    final s = await _stats(t);
    expect((s.jouees, s.gagnees), (1, 0));
  });

  testWidgets('victoires : meilleurs scores séparés, jamais recomptées', (
    t,
  ) async {
    await ouvrir(t);
    for (final (tirage, points) in [(1, 100), (3, 300), (1, 50)]) {
      await ouvrir(t, neuf: false);
      await _pousser(t, _presque(tirage: tirage, points: points));
      await _monterLeRoi(t);
      await t.pumpAndSettle();
      await t.tap(find.text('Quitter'));
      await t.pumpAndSettle();
    }
    final s = await _stats(t);
    expect((s.jouees, s.gagnees), (3, 3));
    expect(s.scores, {'1': 110, '3': 310});

    await ouvrir(t, neuf: false);
    await t.tap(find.bySemanticsLabel('Statistiques'));
    await t.pumpAndSettle();
    expect(find.text('110'), findsOneWidget);
    expect(find.text('310'), findsOneWidget);
    await _ouvrirDepart(t, neuf: false);
    expect(mot('REPRENDRE'), findsNothing);
  });

  testWidgets('app tuée en pleine animation : déjà comptée, une fois', (
    t,
  ) async {
    await ouvrir(t);
    await _pousser(t, _presque());
    await _monterLeRoi(t);
    await t.pump(const Duration(seconds: 1));
    await _ouvrirDepart(t, neuf: false);
    expect(mot('REPRENDRE'), findsNothing);
    final s = await _stats(t);
    expect((s.jouees, s.gagnees), (1, 1));
  });

  testWidgets('la cascade démarre, se termine seule ou d\'un appui', (t) async {
    for (final abreger in [false, true]) {
      await ouvrir(t);
      await _pousser(t, _presque());
      await _monterLeRoi(t);
      expect(find.byType(Cascade), findsOneWidget);
      expect(find.text('Partie gagnée !'), findsNothing);
      await t.pump(const Duration(seconds: 2));
      expect(t.takeException(), isNull);
      if (abreger) {
        await t.tapAt(const Offset(180, 370));
      } else {
        await t.pump(Cascade.duree);
      }
      await t.pump();
      expect(find.byType(Cascade), findsNothing);
      expect(find.text('Partie gagnée !'), findsOneWidget);
      await t.pumpAndSettle();
      // Nouvelle partie : compteurs à zéro.
      await t.tap(find.text('Nouvelle partie'));
      await t.pumpAndSettle();
      expect(mot('00:00'), findsOneWidget);
      expect(mot('0'), findsNWidgets(2));
    }
  });
}
