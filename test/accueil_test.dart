import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/main.dart';
import 'package:pixelium/ui/pixels.dart';
import 'package:pixelium/ui/theme.dart';

const _cle = Key('capture');

Future<void> _ouvrir(
  WidgetTester tester, {
  Brightness mode = Brightness.dark,
  Size taille = const Size(360, 740),
  double texte = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = taille;
  tester.platformDispatcher.platformBrightnessTestValue = mode;
  tester.platformDispatcher.textScaleFactorTestValue = texte;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(const RepaintBoundary(key: _cle, child: Pixelium()));
}

Color _fond(WidgetTester tester) =>
    tester.widgetList<ColoredBox>(find.byType(ColoredBox)).first.color;

Finder _mot(String mot) =>
    find.byWidgetPredicate((w) => w is TextePixel && w.mot == mot);

void main() {
  testWidgets("l'accueil montre Solitaire, Démineur et le bandeau", (t) async {
    await _ouvrir(t);
    expect(_mot('PIXELIUM'), findsOneWidget);
    expect(_mot('SOLITAIRE'), findsOneWidget);
    expect(_mot('DÉMINEUR'), findsOneWidget);
    expect(find.text('Choisis ton jeu'), findsOneWidget);
    expect(find.text("D'autres jeux arrivent"), findsOneWidget);
  });

  testWidgets('le mode du téléphone est suivi, même en cours de route', (
    t,
  ) async {
    await _ouvrir(t, mode: Brightness.light);
    expect(_fond(t), Palette.clair.fond);
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await t.pump();
    expect(_fond(t), Palette.sombre.fond);
  });

  for (final taille in const [Size(320, 568), Size(280, 480)]) {
    for (final echelle in const [1.0, 1.3, 2.0, 3.0]) {
      testWidgets('aucun débordement en $taille, texte x$echelle', (t) async {
        await _ouvrir(t, taille: taille, texte: echelle);
        expect(t.takeException(), isNull);
        // Tout reste dans la largeur, et le bas est atteignable.
        for (final f in [
          _mot('PIXELIUM'),
          _mot('SOLITAIRE'),
          _mot('DÉMINEUR'),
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
    expect(manifeste, isNot(contains('uses-permission')));
    expect(manifeste, contains('android:label="Pixelium"'));
  });

  // Captures pour comparer à la maquette : build/captures (ignoré par git).
  for (final (nom, mode) in [
    ('sombre', Brightness.dark),
    ('clair', Brightness.light),
  ]) {
    testWidgets('capture $nom', (t) async {
      await t.runAsync(() async {
        final dossier =
            '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
        final octets = await File('$dossier/roboto-regular.ttf').readAsBytes();
        await (FontLoader(
          'Roboto',
        )..addFont(Future.value(ByteData.sublistView(octets)))).load();
      });
      await _ouvrir(t, mode: mode);
      await t.runAsync(() async {
        final rendu = t.renderObject<RenderRepaintBoundary>(find.byKey(_cle));
        final image = await rendu.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('build/captures/accueil_$nom.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        image.dispose();
      });
    });
  }
}
