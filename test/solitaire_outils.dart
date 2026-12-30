import 'package:pixelium/jeux/cartes/cartes.dart';
import 'package:pixelium/jeux/solitaire/regles.dart';

const _rangs = {'A': 1, 'V': 11, 'D': 12, 'R': 13};
const _enseignes = {
  '♥': Enseigne.coeur,
  '♠': Enseigne.pique,
  '♦': Enseigne.carreau,
  '♣': Enseigne.trefle,
};

/// « 10♥ », « R♠ »…
Carte c(String s) {
  final rang = s.substring(0, s.length - 1);
  return Carte.de(
    _rangs[rang] ?? int.parse(rang),
    _enseignes[s.substring(s.length - 1)]!,
  );
}

/// Partie préparée : les cartes non citées vont sous la pile [reste].
PartieSolitaire monter(
  Map<int, List<String>> piles, {
  Map<int, int> cachees = const {},
  int tirage = 1,
  int reste = PartieSolitaire.pioche,
  int points = 0,
  int coups = 0,
}) {
  final listes = List.generate(
    PartieSolitaire.nombrePiles,
    (i) => [for (final s in piles[i] ?? <String>[]) c(s).id],
  );
  final prises = {for (final l in listes) ...l};
  final autres = [
    for (var i = 0; i < 52; i++)
      if (!prises.contains(i)) i,
  ];
  listes[reste] = [...autres, ...listes[reste]];
  return PartieSolitaire.depuis({
    'tirage': tirage,
    'piles': listes,
    'cachees': [
      for (var i = 0; i < listes.length; i++)
        i == PartieSolitaire.pioche
            ? listes[i].length
            : (cachees[i] ?? 0) + (i == reste ? autres.length : 0),
    ],
    'points': points,
    'historique': List.generate(coups, (_) => [0, 1, 1, 0, 0]),
  })!;
}

/// Toutes les cartes d'une enseigne, de l'as à [jusqua].
List<String> suite(String enseigne, [int jusqua = 13]) => [
  for (var r = 1; r <= jusqua; r++)
    '${const {1: 'A', 11: 'V', 12: 'D', 13: 'R'}[r] ?? r}$enseigne',
];
