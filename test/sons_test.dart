import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/donnees/sons.dart';
import 'package:pixelium/jeux/demineur/regles.dart';
import 'package:pixelium/jeux/solitaire/ecran_solitaire.dart';
import 'package:pixelium/ui/ecran_parametres.dart';

import 'demineur_outils.dart';
import 'outils.dart';
import 'solitaire_outils.dart';

Future<void> _appuyer(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> _couperLesSons(WidgetTester t) async {
  await ouvrir(t);
  await _appuyer(t, find.bySemanticsLabel('Paramètres'));
  await _appuyer(t, find.text('Coupés'));
}

/// Redémarre l'app, puis ouvre une partie de Débutant.
Future<void> _demineur(WidgetTester t, {bool neuf = true}) async {
  await ouvrir(t, neuf: neuf);
  await _appuyer(t, mot('DÉMINEUR'));
  await choisir(t, Niveau.debutant);
}

/// Gagne une partie de Solitaire préparée : une carte posée, puis la dernière.
Future<void> _solitaire(WidgetTester t, {bool neuf = true}) async {
  await ouvrir(t, neuf: neuf);
  t
      .state<NavigatorState>(find.byType(Navigator))
      .push(
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => EcranSolitaire(
            1,
            reprise: monter({
              2: suite('♥'),
              3: suite('♠'),
              4: suite('♦'),
              5: suite('♣', 11),
              6: ['D♣'],
              7: ['R♣'],
            }),
          ),
        ),
      );
  await t.pumpAndSettle();
  for (final carte in ['D♣', 'R♣']) {
    await t.tap(find.byKey(ValueKey('carte_${c(carte).id}')));
    await t.pumpAndSettle();
  }
}

/// Une case ouverte, un drapeau, puis la mine.
Future<void> _perdre(WidgetTester t) async {
  await appuyer(t, 40);
  final p = partie(t);
  await appuyerLong(t, p.mines.first);
  await appuyer(t, p.mines.last);
}

void main() {
  testWidgets('Démineur : case ouverte, mine et victoire', (t) async {
    await _demineur(t);
    await _perdre(t);
    // Le drapeau est muet.
    expect(sonsJoues, [Son.caseOuverte, Son.mine]);

    await _demineur(t);
    await appuyer(t, 40);
    await gagner(t);
    expect(sonsJoues.last, Son.victoire);
    expect(sonsJoues.where((s) => s == Son.victoire), hasLength(1));
    expect(sonsJoues, isNot(contains(Son.mine)));
  });

  testWidgets('Solitaire : carte posée et victoire', (t) async {
    await _solitaire(t);
    expect(sonsJoues, [Son.carte, Son.victoire]);
  });

  testWidgets('sons coupés : silence, même après redémarrage', (t) async {
    await _couperLesSons(t);
    await _demineur(t, neuf: false);
    await _perdre(t);
    expect(sonsJoues, isEmpty);
    await _solitaire(t, neuf: false);
    expect(sonsJoues, isEmpty);

    // Réactivés, ils reviennent et le restent.
    await ouvrir(t, neuf: false);
    await _appuyer(t, find.bySemanticsLabel('Paramètres'));
    await _appuyer(t, find.text('Activés'));
    await _solitaire(t, neuf: false);
    expect(sonsJoues, [Son.carte, Son.victoire]);
  });

  test('chaque son a son fichier, court et distinct', () {
    final contenus = <String>{};
    for (final son in Son.values) {
      final octets = File(son.asset).readAsBytesSync();
      expect(String.fromCharCodes(octets.take(4)), 'RIFF');
      expect(octets.length, lessThan(40000));
      contenus.add(octets.join(','));
    }
    expect(contenus, hasLength(Son.values.length));
  });

  test("les mentions disent l'origine des sons", () {
    final (_, texte) = EcranMentions.paragraphes.firstWhere(
      (p) => p.$1 == 'Sons',
    );
    expect(texte, contains('créés pour Pixelium'));
    expect(texte, contains('libres de droits'));
  });
}
