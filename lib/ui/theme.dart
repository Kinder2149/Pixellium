import 'package:flutter/widgets.dart';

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

  /// Palette selon le mode du téléphone.
  static Palette de(BuildContext context) =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark
      ? sombre
      : clair;
}

/// Couleurs des jeux, identiques en sombre et en clair.
abstract final class CouleursJeux {
  static const solitaire = Color(0xFF2F9E5B);
  static const demineur = Color(0xFF4A78D6);
}
