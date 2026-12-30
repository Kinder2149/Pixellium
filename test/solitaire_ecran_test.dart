import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/jeux/cartes/plateau.dart';
import 'package:pixelium/jeux/solitaire/ecran_solitaire.dart';
import 'package:pixelium/jeux/solitaire/regles.dart';

import 'outils.dart';
import 'solitaire_outils.dart';

const _d = PartieSolitaire.defausse;
const _c1 = 6, _c2 = 7, _c3 = 8;

Finder _carte(String s) => find.byKey(ValueKey('carte_${c(s).id}'));
Finder _place(int i) => find.byKey(ValueKey('place_$i'));

PartieSolitaire _partie(WidgetTester t) {
  final p = t.widget<PlateauCartes>(find.byType(PlateauCartes));
  return PartieSolitaire.depuis({
    'tirage': 1,
    'piles': [
      for (final pile in p.piles) [for (final c in pile.cartes) c.id],
    ],
    'cachees': [for (final pile in p.piles) pile.cachees],
    'historique': <List<int>>[],
  })!;
}

/// Haut de la carte : la partie visible d'une carte recouverte.
Offset _haut(WidgetTester t, Finder f) =>
    t.getRect(f).topCenter + const Offset(0, 8);

Future<void> _appuyer(WidgetTester t, Offset point) async {
  await t.tapAt(point);
  await t.pumpAndSettle();
}

Future<void> _glisser(WidgetTester t, Finder carte, Offset vers) async {
  final depart = _haut(t, carte);
  final geste = await t.startGesture(depart);
  for (var i = 1; i <= 4; i++) {
    await geste.moveTo(Offset.lerp(depart, vers, i / 4)!);
    await t.pump();
  }
  await geste.up();
  await t.pumpAndSettle();
}

Future<void> _installer(
  WidgetTester t,
  PartieSolitaire partie, {
  Size taille = const Size(360, 740),
  double texte = 1,
}) async {
  await ouvrir(t, taille: taille, texte: texte);
  t
      .state<NavigatorState>(find.byType(Navigator))
      .push(
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) =>
              EcranSolitaire(partie.tirage, reprise: partie),
        ),
      );
  await t.pumpAndSettle();
}

PartieSolitaire _essai() => monter(
  {
    _c1: ['2♣', '7♥', '6♠'],
    _c2: ['8♣'],
    _c3: ['8♦'],
    _d: ['A♠'],
  },
  cachees: {_c1: 1},
);

void main() {
  testWidgets("depuis l'accueil, le réglage choisit 1 ou 3 cartes", (t) async {
    await ouvrir(t);
    for (final (libelle, detail, nombre) in [
      (null, 'tirage : 3 cartes', 3),
      ('1 carte', 'tirage : 1 carte', 1),
    ]) {
      if (libelle != null) {
        await t.tap(find.bySemanticsLabel('Paramètres'));
        await t.pumpAndSettle();
        await t.tap(find.text(libelle));
        await t.pumpAndSettle();
        // Le choix survit à la fermeture de l'app.
        await ouvrir(t, neuf: false);
      }
      await t.tap(mot('SOLITAIRE'));
      await t.pumpAndSettle();
      expect(find.text(detail), findsOneWidget);
      await t.tap(find.text('Distribuer'));
      await t.pumpAndSettle();
      // La partie du premier tour attend : abandon confirmé.
      if (libelle != null) {
        await t.tap(find.text('Nouvelle partie').last);
        await t.pumpAndSettle();
      }
      await _appuyer(t, t.getCenter(_place(0)));
      expect(_partie(t).piles[_d].longueur, nombre);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
    }
  });

  testWidgets('glisser une suite, puis annuler', (t) async {
    await _installer(t, _essai());
    await _glisser(t, _carte('7♥'), t.getRect(_carte('8♣')).center);
    expect(_partie(t).piles[_c2].cartes, [c('8♣'), c('7♥'), c('6♠')]);
    expect(t.getRect(_carte('7♥')).left, t.getRect(_carte('8♣')).left);
    expect(find.bySemanticsLabel('2 de trèfle'), findsOneWidget);
    await t.tap(find.text('Annuler'));
    await t.pumpAndSettle();
    expect(_partie(t).piles[_c1].cartes, [c('2♣'), c('7♥'), c('6♠')]);
    expect(find.bySemanticsLabel('2 de trèfle'), findsNothing);
  });

  testWidgets('un coup interdit ramène les cartes à leur place', (t) async {
    await _installer(t, _essai());
    final avant = [t.getRect(_carte('7♥')), t.getRect(_carte('6♠'))];
    for (final vers in [t.getCenter(_place(2)), const Offset(300, 700)]) {
      await _glisser(t, _carte('7♥'), vers);
      expect([t.getRect(_carte('7♥')), t.getRect(_carte('6♠'))], avant);
      expect(_partie(t).piles[_c1].longueur, 3);
    }
  });

  testWidgets('un appui envoie la carte vers une place possible', (t) async {
    await _installer(t, _essai());
    await _appuyer(t, t.getCenter(_carte('A♠')));
    expect(_partie(t).piles[3].cartes, [c('A♠')]);
    await _appuyer(t, _haut(t, _carte('7♥')));
    expect(_partie(t).piles[_c2].longueur, 3);
    // Aucune place : rien ne bouge.
    await _appuyer(t, t.getCenter(_carte('8♦')));
    expect(_partie(t).piles[_c3].cartes, [c('8♦')]);
  });

  testWidgets('la victoire est annoncée', (t) async {
    await _installer(
      t,
      monter({
        2: suite('♥'),
        3: suite('♠'),
        4: suite('♦'),
        5: suite('♣', 12),
        _c1: ['R♣'],
      }),
    );
    expect(find.text('Partie gagnée !'), findsNothing);
    await _glisser(t, _carte('R♣'), t.getCenter(_place(5)));
    expect(find.text('Partie gagnée !'), findsOneWidget);
    await t.tap(find.text('Nouvelle partie'));
    await t.pumpAndSettle();
    expect(find.text('Partie gagnée !'), findsNothing);
    expect(_partie(t).piles[0].longueur, 24);
  });

  for (final (taille, texte) in const [
    (Size(320, 568), 1.0),
    (Size(320, 568), 2.0),
    (Size(640, 360), 1.0),
  ]) {
    testWidgets('tout tient en $taille, texte x$texte', (t) async {
      // La plus longue colonne possible : 6 cachées et 13 visibles.
      final longue = [
        '2♥',
        '3♥',
        '4♥',
        '5♥',
        '6♥',
        '7♥',
        'R♠',
        'D♦',
        'V♠',
        '10♦',
        '9♠',
        '8♦',
        '7♠',
        '6♦',
        '5♠',
        '4♦',
        '3♠',
        '2♦',
        'A♠',
      ];
      await _installer(
        t,
        monter({12: longue}, cachees: {12: 6}),
        taille: taille,
        texte: texte,
      );
      expect(t.takeException(), isNull);
      final bouton = t.getRect(find.text('Annuler'));
      expect(bouton.bottom, lessThanOrEqualTo(taille.height));
      final bas = t.getRect(_carte('A♠'));
      expect(bas.bottom, lessThanOrEqualTo(bouton.top));
      expect(bas.right, lessThanOrEqualTo(taille.width));
      if (taille.width == 320) {
        expect(bas.width, greaterThanOrEqualTo(40));
      }
    });
  }
}
