import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../donnees/depot_reglages.dart';

/// Couleurs de la charte (maquettes/accueil.html).
class Palette {
  const Palette._({
    required this.luminosite,
    required this.fond,
    required this.texte,
    required this.doux,
    required this.titre,
    required this.ombre,
    required this.bandeau,
  });

  final Brightness luminosite;
  final Color fond, texte, doux, titre, ombre, bandeau;

  static const sombre = Palette._(
    luminosite: Brightness.dark,
    fond: Color(0xFF15131F),
    texte: Color(0xFFF4F0E6),
    doux: Color(0xFFAAA4BD),
    titre: Color(0xFFFFD23F),
    ombre: Color(0xFFB0412F),
    bandeau: Color(0xFF242033),
  );

  static const clair = Palette._(
    luminosite: Brightness.light,
    fond: Color(0xFFF3ECDC),
    texte: Color(0xFF2A2438),
    doux: Color(0xFF665E75),
    titre: Color(0xFFC23B2E),
    ombre: Color(0xFFF0B429),
    bandeau: Color(0xFFE4DAC4),
  );

  /// Palette selon le réglage d'apparence. Réservée à l'accueil, aux
  /// paramètres et aux statistiques : les écrans de jeu gardent leurs couleurs.
  static Palette de(BuildContext context) =>
      switch (Reglages.de(context).apparence) {
        Apparence.sombre => sombre,
        Apparence.clair => clair,
        Apparence.telephone =>
          MediaQuery.platformBrightnessOf(context) == Brightness.dark
              ? sombre
              : clair,
      };
}

/// Met les réglages à portée de tous les écrans.
class Reglages extends InheritedNotifier<DepotReglages> {
  const Reglages({
    super.key,
    required DepotReglages depot,
    required super.child,
  }) : super(notifier: depot);

  static DepotReglages de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Reglages>()!.notifier!;
}

/// Fond commun des écrans qui suivent le réglage d'apparence : couleurs,
/// barres du téléphone, texte par défaut et défilement si la place manque.
class FondPixelium extends StatelessWidget {
  const FondPixelium({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.de(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (palette.luminosite == Brightness.dark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
              .copyWith(
                statusBarColor: const Color(0x00000000),
                systemNavigationBarColor: palette.fond,
              ),
      child: ColoredBox(
        color: palette.fond,
        child: DefaultTextStyle(
          style: TextStyle(
            fontFamily: 'Roboto',
            color: palette.doux,
            fontSize: 15,
          ),
          textAlign: TextAlign.center,
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Couleurs des jeux, identiques en sombre et en clair.
abstract final class CouleursJeux {
  static const solitaire = Color(0xFF2F9E5B);
  static const demineur = Color(0xFF4A78D6);
}
