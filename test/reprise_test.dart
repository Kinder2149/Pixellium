import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/jeux/demineur/regles.dart';

import 'demineur_outils.dart';
import 'outils.dart';

const _avertissement =
    'Une partie est en cours. En commencer une nouvelle '
    'la comptera comme une défaite.';

void _arrierePlan(WidgetTester t) {
  for (final etat in const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    t.binding.handleAppLifecycleStateChanged(etat);
  }
}

void _premierPlan(WidgetTester t) {
  for (final etat in const [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    t.binding.handleAppLifecycleStateChanged(etat);
  }
}

/// Relance l'app sans vider le stockage, jusqu'au départ du Démineur.
Future<void> _relancer(WidgetTester t) async {
  await ouvrir(t, neuf: false);
  await t.tap(mot('DÉMINEUR'));
  await t.pumpAndSettle();
}

Future<void> _reprendre(WidgetTester t) async {
  await t.tap(mot('REPRENDRE'));
  // Sans avancer l'horloge : le chronomètre affiché est celui retrouvé.
  await t.pump();
  await t.pump();
}

/// Débutant commencé : une ouverture et un drapeau.
Future<void> _commencer(WidgetTester t) async {
  await ouvrirNiveaux(t);
  await choisir(t, Niveau.debutant);
  await appuyer(t, 40);
  final p = partie(t);
  await appuyerLong(
    t,
    List.generate(81, (i) => i).firstWhere((i) => !p.ouvertes.contains(i)),
  );
}

Future<void> _retour(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
}

void main() {
  testWidgets('chargement, puis Nouvelle partie seule', (t) async {
    await ouvrir(t);
    await t.tap(mot('DÉMINEUR'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('Chargement…'), findsOneWidget);
    expect(find.text('Nouvelle partie'), findsNothing);
    await t.pumpAndSettle();
    expect(find.text('Chargement…'), findsNothing);
    expect(find.text('Nouvelle partie'), findsOneWidget);
    expect(mot('REPRENDRE'), findsNothing);
  });

  testWidgets('app fermée en pleine partie : même grille, même temps', (
    t,
  ) async {
    await _commencer(t);
    await t.pump(const Duration(seconds: 41));
    final p = partie(t);
    _arrierePlan(t);
    await t.pump(const Duration(seconds: 60));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 5));
    _premierPlan(t);
    await _relancer(t);
    expect(find.text('Débutant, 00:41, 9 mines restantes'), findsOneWidget);
    await _reprendre(t);
    final q = partie(t);
    expect(q, isNot(same(p)));
    expect(q.niveau, Niveau.debutant);
    expect(q.mines, p.mines);
    expect(q.ouvertes, p.ouvertes);
    expect(q.drapeaux, p.drapeaux);
    expect(mot('041'), findsOneWidget);
    expect(mot('009'), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    expect(mot('043'), findsOneWidget);
  });

  testWidgets('app tuée sans prévenir : le dernier coup est gardé', (t) async {
    await _commencer(t);
    final p = partie(t);
    await _relancer(t);
    await _reprendre(t);
    expect(partie(t).ouvertes, p.ouvertes);
    expect(partie(t).drapeaux, p.drapeaux);
  });

  testWidgets('retour : la partie attend avec son temps', (t) async {
    await _commencer(t);
    await t.pump(const Duration(seconds: 7));
    await _retour(t);
    expect(find.text('Débutant, 00:07, 9 mines restantes'), findsOneWidget);
    await t.pump(const Duration(seconds: 30));
    await _reprendre(t);
    expect(mot('007'), findsOneWidget);
  });

  testWidgets('pas de Reprendre sans premier coup', (t) async {
    await ouvrirNiveaux(t);
    await choisir(t, Niveau.debutant);
    await _retour(t);
    expect(mot('REPRENDRE'), findsNothing);
  });

  for (final gagnee in [true, false]) {
    testWidgets('partie ${gagnee ? 'gagnée' : 'perdue'} : plus de Reprendre', (
      t,
    ) async {
      await _commencer(t);
      if (gagnee) {
        await gagner(t);
      } else {
        final p = partie(t);
        await appuyer(t, p.mines.firstWhere((m) => !p.drapeaux.contains(m)));
      }
      expect(partie(t).finie, isTrue);
      await _relancer(t);
      expect(mot('REPRENDRE'), findsNothing);
    });
  }

  testWidgets('Nouvelle partie : avertit, Annuler garde la partie', (t) async {
    await _commencer(t);
    await _retour(t);
    await choisir(t, Niveau.expert);
    expect(find.text(_avertissement), findsOneWidget);
    expect(grille, findsNothing);
    await t.tap(find.text('Annuler'));
    await t.pumpAndSettle();
    expect(mot('REPRENDRE'), findsOneWidget);

    await choisir(t, Niveau.expert);
    await t.tap(find.text('Nouvelle partie').last);
    await t.pumpAndSettle();
    expect(partie(t).niveau, Niveau.expert);
    expect(partie(t).etat, Etat.neuve);
    await _relancer(t);
    expect(mot('REPRENDRE'), findsNothing);
  });

  testWidgets('le visage avertit en pleine partie', (t) async {
    await _commencer(t);
    await t.pump(const Duration(seconds: 3));
    final p = partie(t);
    await t.tap(find.bySemanticsLabel('Nouvelle partie'));
    await t.pumpAndSettle();
    expect(find.text(_avertissement), findsOneWidget);
    await t.pump(const Duration(seconds: 30));
    await t.tap(find.text('Annuler'));
    await t.pump();
    expect(mot('003'), findsOneWidget, reason: 'arrêté pendant le message');
    await t.pumpAndSettle();
    expect(partie(t), same(p));

    await t.tap(find.bySemanticsLabel('Nouvelle partie'));
    await t.pumpAndSettle();
    await t.tap(find.text('Nouvelle partie'));
    await t.pumpAndSettle();
    expect(partie(t).etat, Etat.neuve);
    expect(mot('000'), findsOneWidget);
    await _relancer(t);
    expect(mot('REPRENDRE'), findsNothing);
  });

  testWidgets('départ et avertissement tiennent sur 320x568', (t) async {
    for (final texte in const [1.0, 2.0]) {
      await ouvrirNiveaux(t, taille: const Size(320, 568), texte: texte);
      await choisir(t, Niveau.debutant);
      await appuyer(t, 40);
      await _retour(t);
      expect(t.takeException(), isNull);
      await choisir(t, Niveau.intermediaire);
      expect(t.takeException(), isNull);
      for (final f in [find.text(_avertissement), find.text('Annuler')]) {
        expect(t.getRect(f).left, greaterThanOrEqualTo(0));
        expect(t.getRect(f).right, lessThanOrEqualTo(320));
      }
      await t.ensureVisible(find.text('Annuler'));
      await t.tap(find.text('Annuler'));
      await t.pumpAndSettle();
    }
  });

  test('données illisibles ou fausses : pas de partie', () {
    expect(PartieDemineur.depuis({}), isNull);
    expect(
      PartieDemineur.depuis({
        'niveau': 'debutant',
        'mines': [999],
        'ouvertes': <int>[],
        'drapeaux': <int>[],
      }),
      isNull,
    );
  });
}
