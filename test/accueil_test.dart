import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/ui/theme.dart';

import 'outils.dart';

void main() {
  testWidgets("l'accueil montre Solitaire, Démineur et le bandeau", (t) async {
    await ouvrir(t);
    expect(mot('PIXELIUM'), findsOneWidget);
    expect(mot('SOLITAIRE'), findsOneWidget);
    expect(mot('DÉMINEUR'), findsOneWidget);
    expect(find.text('Choisis ton jeu'), findsOneWidget);
    expect(find.text("D'autres jeux arrivent"), findsOneWidget);
  });

  testWidgets('le mode du téléphone est suivi, même en cours de route', (
    t,
  ) async {
    await ouvrir(t, mode: Brightness.light);
    expect(fond(t), Palette.clair.fond);
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await t.pump();
    expect(fond(t), Palette.sombre.fond);
  });

  for (final taille in const [Size(320, 568), Size(280, 480)]) {
    for (final echelle in const [1.0, 1.3, 2.0, 3.0]) {
      testWidgets('aucun débordement en $taille, texte x$echelle', (t) async {
        await ouvrir(t, taille: taille, texte: echelle);
        expect(t.takeException(), isNull);
        // Tout reste dans la largeur, et le bas est atteignable.
        for (final f in [
          mot('PIXELIUM'),
          mot('SOLITAIRE'),
          mot('DÉMINEUR'),
          find.text('Choisis ton jeu'),
          find.text("D'autres jeux arrivent"),
        ]) {
          final cadre = t.getRect(f);
          expect(cadre.left, greaterThanOrEqualTo(0));
          expect(cadre.right, lessThanOrEqualTo(taille.width));
        }
        await t.drag(find.byType(CustomScrollView), const Offset(0, -2000));
        await t.pumpAndSettle();
        expect(
          t.getRect(find.text("D'autres jeux arrivent")).bottom,
          lessThanOrEqualTo(taille.height),
        );
      });
    }
  }

  test("la version livrée ne demande aucune permission", () {
    final manifeste = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    // Une ligne `tools:node="remove"` retire une permission : elle est permise.
    final demandees = RegExp(r'<uses-permission[^>]*>')
        .allMatches(manifeste)
        .where((m) => !m[0]!.contains('tools:node="remove"'));
    expect(demandees, isEmpty);
    expect(manifeste, contains('android:label="Pixelium"'));
  });
}
