// Captures pour comparer aux maquettes : build/captures.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'outils.dart';

void main() {
  for (final (nom, mode) in [
    ('sombre', Brightness.dark),
    ('clair', Brightness.light),
  ]) {
    testWidgets('captures $nom', (t) async {
      await chargerPolices(t);
      await ouvrir(t, mode: mode);
      await capturer(t, 'accueil_$nom');
      await t.tap(find.bySemanticsLabel('Paramètres'));
      await t.pumpAndSettle();
      await capturer(t, 'parametres_$nom');
      await t.tap(find.text('Mentions légales'));
      await t.pumpAndSettle();
      await capturer(t, 'mentions_$nom');
    });
  }
}
