import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/ui/ecran_parametres.dart';
import 'package:pixelium/ui/theme.dart';

import 'outils.dart';

final _engrenage = find.bySemanticsLabel('Paramètres');
final _retour = find.bySemanticsLabel('Retour');

Future<void> _appuyer(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('les paramètres s\'ouvrent depuis l\'accueil', (t) async {
    await ouvrir(t);
    await _appuyer(t, _engrenage);
    expect(mot('PARAMÈTRES'), findsOneWidget);
    expect(find.text('Version'), findsOneWidget);
    expect(find.text(versionPixelium), findsOneWidget);
    await _appuyer(t, _retour);
    expect(mot('PIXELIUM'), findsOneWidget);
  });

  testWidgets('le choix agit tout de suite et survit au redémarrage', (
    t,
  ) async {
    await ouvrir(t, mode: Brightness.dark);
    await _appuyer(t, _engrenage);
    await _appuyer(t, find.text('Clair'));
    expect(fond(t), Palette.clair.fond);
    await _appuyer(t, _retour);
    expect(fond(t), Palette.clair.fond);

    await ouvrir(t, mode: Brightness.dark, neuf: false);
    expect(fond(t), Palette.clair.fond);

    await _appuyer(t, _engrenage);
    await _appuyer(t, find.text('Sombre'));
    await ouvrir(t, mode: Brightness.light, neuf: false);
    expect(fond(t), Palette.sombre.fond);

    // Retour à « comme le téléphone », suivi en cours de route.
    await _appuyer(t, _engrenage);
    await _appuyer(t, find.text('Téléphone'));
    expect(fond(t), Palette.clair.fond);
    await ouvrir(t, mode: Brightness.light, neuf: false);
    expect(fond(t), Palette.clair.fond);
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await t.pump();
    expect(fond(t), Palette.sombre.fond);
  });

  testWidgets('les mentions légales se lisent', (t) async {
    await ouvrir(t);
    await _appuyer(t, _engrenage);
    await _appuyer(t, find.text('Mentions légales'));
    expect(mot('MENTIONS LÉGALES'), findsOneWidget);
    for (final (titre, texte) in EcranMentions.paragraphes) {
      expect(find.text(titre), findsOneWidget);
      expect(find.text(texte), findsOneWidget);
    }
  });

  test('la version affichée est celle de pubspec.yaml', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('version: $versionPixelium+'),
    );
  });

  for (final taille in const [Size(320, 568), Size(280, 480)]) {
    for (final echelle in const [1.0, 1.3, 2.0, 3.0]) {
      testWidgets('aucun débordement en $taille, texte x$echelle', (t) async {
        await ouvrir(t, taille: taille, texte: echelle);
        await _appuyer(t, _engrenage);
        expect(t.takeException(), isNull);
        for (final libelle in ['Téléphone', 'Sombre', 'Clair', 'Version']) {
          await t.ensureVisible(find.text(libelle));
          final cadre = t.getRect(find.text(libelle));
          expect(cadre.left, greaterThanOrEqualTo(0));
          expect(cadre.right, lessThanOrEqualTo(taille.width));
        }
        await _appuyer(t, find.text('Mentions légales'));
        expect(t.takeException(), isNull);
        final dernier = find.text(EcranMentions.paragraphes.last.$2);
        await t.ensureVisible(dernier);
        await t.pumpAndSettle();
        expect(t.getRect(dernier).right, lessThanOrEqualTo(taille.width));
      });
    }
  }
}
