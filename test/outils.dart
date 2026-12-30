import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelium/donnees/depot_reglages.dart';
import 'package:pixelium/donnees/sons.dart';
import 'package:pixelium/main.dart';
import 'package:pixelium/ui/pixels.dart';
// Fournis par shared_preferences : le faux stockage des tests.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _cle = Key('capture');

/// Les sons demandés depuis le dernier [ouvrir].
final sonsJoues = <Son>[];

/// Lance l'app. [neuf] : stockage vide, comme au premier lancement ;
/// sinon l'app redémarre avec ce qui a été enregistré.
Future<void> ouvrir(
  WidgetTester tester, {
  Brightness mode = Brightness.dark,
  Size taille = const Size(360, 740),
  double texte = 1,
  bool neuf = true,
}) async {
  sonsJoues.clear();
  lecteurSons = sonsJoues.add;
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = taille;
  tester.platformDispatcher.platformBrightnessTestValue = mode;
  tester.platformDispatcher.textScaleFactorTestValue = texte;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  if (neuf) {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  }
  // Retire l'app précédente : rien ne survit en mémoire.
  await tester.pumpWidget(const SizedBox());
  final reglages = await DepotReglages.charger();
  await tester.pumpWidget(
    RepaintBoundary(
      key: _cle,
      child: Pixelium(reglages: reglages),
    ),
  );
}

/// Couleur de fond de l'écran au premier plan.
Color fond(WidgetTester tester) =>
    tester.widgetList<ColoredBox>(find.byType(ColoredBox)).first.color;

Finder mot(String mot) =>
    find.byWidgetPredicate((w) => w is TextePixel && w.mot == mot);

Future<void> chargerPolices(WidgetTester tester) async {
  await tester.runAsync(() async {
    final dossier =
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    final police = FontLoader('Roboto');
    for (final nom in ['roboto-regular.ttf', 'roboto-bold.ttf']) {
      final octets = await File('$dossier/$nom').readAsBytes();
      police.addFont(Future.value(ByteData.sublistView(octets)));
    }
    await police.load();
  });
}

/// Image de l'écran dans build/captures (ignoré par git).
Future<void> capturer(WidgetTester tester, String nom) async {
  await tester.runAsync(() async {
    final rendu = tester.renderObject<RenderRepaintBoundary>(find.byKey(_cle));
    final image = await rendu.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('build/captures/$nom.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
    image.dispose();
  });
}
