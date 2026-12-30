import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Parties en attente gardées sur le téléphone, une au plus par jeu.
class DepotParties {
  const DepotParties();

  String _cle(String jeu) => 'partie_$jeu';

  /// Rend null s'il n'y a pas de partie, ou si elle est illisible.
  Future<Map<String, dynamic>?> lire(String jeu) async {
    final texte = await SharedPreferencesAsync().getString(_cle(jeu));
    if (texte == null) return null;
    try {
      return jsonDecode(texte) as Map<String, dynamic>;
    } on FormatException {
      return null;
    }
  }

  Future<void> enregistrer(String jeu, Map<String, dynamic> partie) =>
      SharedPreferencesAsync().setString(_cle(jeu), jsonEncode(partie));

  /// La partie est terminée : plus rien à reprendre.
  Future<void> effacer(String jeu) =>
      SharedPreferencesAsync().remove(_cle(jeu));

  /// Partie en cours abandonnée pour une nouvelle : c'est une défaite.
  /// Seul passage de tous les abandons ; l'étape 5 la comptera ici.
  Future<void> abandonner(String jeu) => effacer(jeu);
}
