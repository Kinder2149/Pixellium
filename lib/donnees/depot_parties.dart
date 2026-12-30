import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'depot_statistiques.dart';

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
  /// Seul passage de tous les abandons : la défaite est comptée ici.
  Future<void> abandonner(String jeu) async {
    final partie = await lire(jeu);
    if (partie != null) {
      await const DepotStatistiques().terminer(
        jeu,
        numero(partie),
        gagnee: false,
        niveau: partie['niveau'] as String?,
        score: partie['points'] as int?,
      );
    }
    await effacer(jeu);
  }

  /// Numéro de la partie gardée, qui évite de la compter deux fois.
  static int numero(Map<String, dynamic> partie) => partie['id'] as int? ?? 0;
}
