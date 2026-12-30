import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Chiffres gardés d'un jeu.
typedef Statistiques = ({
  int jouees,
  int gagnees,
  Map<String, Duration> records,
  Map<String, int> scores,
});

/// Statistiques gardées sur le téléphone, une entrée par jeu.
///
/// Chaque partie porte un numéro : le dernier compté est écrit avec les
/// chiffres, si bien qu'une partie reprise, ou dont la fin est signalée deux
/// fois, n'est jamais comptée deux fois.
class DepotStatistiques {
  const DepotStatistiques();

  String _cle(String jeu) => 'statistiques_$jeu';

  // Les opérations passent une à une : deux écritures ne s'écrasent pas.
  static Future<void>? _derniere;

  static Future<T> _aSonTour<T>(Future<T> Function() operation) {
    final avant = _derniere;
    final resultat = avant == null
        ? operation()
        : avant.then((_) => operation(), onError: (_) => operation());
    _derniere = resultat;
    void liberer() {
      if (identical(_derniere, resultat)) _derniere = null;
    }

    resultat.then((_) => liberer(), onError: (_) => liberer());
    return resultat;
  }

  Future<Map<String, dynamic>> _donnees(String jeu) async {
    final texte = await SharedPreferencesAsync().getString(_cle(jeu));
    if (texte == null) return {};
    try {
      return jsonDecode(texte) as Map<String, dynamic>;
    } on FormatException {
      return {};
    }
  }

  Future<void> _ecrire(String jeu, Map<String, dynamic> donnees) =>
      SharedPreferencesAsync().setString(_cle(jeu), jsonEncode(donnees));

  Future<Statistiques> lire(String jeu) => _aSonTour(() async {
    final d = await _donnees(jeu);
    final records = d['records'] as Map<String, dynamic>? ?? {};
    return (
      jouees: d['jouees'] as int? ?? 0,
      gagnees: d['gagnees'] as int? ?? 0,
      records: {
        for (final r in records.entries)
          r.key: Duration(milliseconds: r.value as int),
      },
      scores: (d['scores'] as Map<String, dynamic>? ?? {}).cast<String, int>(),
    );
  });

  static bool _compterDebut(Map<String, dynamic> d, int partie) {
    if (d['commencee'] == partie) return false;
    d['commencee'] = partie;
    d['jouees'] = (d['jouees'] as int? ?? 0) + 1;
    return true;
  }

  /// Premier coup de la partie : elle compte comme jouée.
  Future<void> commencer(String jeu, int partie) => _aSonTour(() async {
    final d = await _donnees(jeu);
    if (_compterDebut(d, partie)) await _ecrire(jeu, d);
  });

  /// Partie gagnée ou perdue (l'abandon est une défaite). [niveau] et [duree]
  /// servent au meilleur temps d'une victoire, [niveau] et [score] au meilleur
  /// score de toute partie terminée.
  Future<void> terminer(
    String jeu,
    int partie, {
    required bool gagnee,
    String? niveau,
    Duration? duree,
    int? score,
  }) => _aSonTour(() async {
    final d = await _donnees(jeu);
    if (d['finie'] == partie) return;
    _compterDebut(d, partie);
    d['finie'] = partie;
    if (niveau != null && score != null && score > 0) {
      final scores = d['scores'] as Map<String, dynamic>? ?? {};
      if (score > (scores[niveau] as int? ?? 0)) scores[niveau] = score;
      d['scores'] = scores;
    }
    if (gagnee) {
      d['gagnees'] = (d['gagnees'] as int? ?? 0) + 1;
      if (niveau != null && duree != null) {
        final records = d['records'] as Map<String, dynamic>? ?? {};
        final ancien = records[niveau] as int?;
        if (ancien == null || duree.inMilliseconds < ancien) {
          records[niveau] = duree.inMilliseconds;
        }
        d['records'] = records;
      }
    }
    await _ecrire(jeu, d);
  });
}
