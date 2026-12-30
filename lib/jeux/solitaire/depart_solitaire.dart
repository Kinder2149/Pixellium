import 'package:flutter/widgets.dart';

import '../../donnees/depot_parties.dart';
import '../../ui/ecran_depart.dart';
import '../../ui/pixels.dart';
import '../../ui/theme.dart';
import 'ecran_solitaire.dart';
import 'regles.dart';

/// Départ du Solitaire : pas de niveau, le tirage vient des paramètres.
class DepartSolitaire extends StatelessWidget {
  const DepartSolitaire({super.key});

  static const route = '/solitaire';

  @override
  Widget build(BuildContext context) {
    final tirage = Reglages.de(context).cartesTirees;
    return EcranDepart(
      jeu: EcranSolitaire.jeu,
      titre: 'SOLITAIRE',
      logo: Dessins.solitaire,
      couleur: CouleursJeux.solitaire,
      choix: [
        (
          nom: 'Distribuer',
          detail: tirage == 1 ? 'tirage : 1 carte' : 'tirage : 3 cartes',
          ecran: (_) => EcranSolitaire(tirage),
        ),
      ],
      reprise: _reprise,
    );
  }

  static Reprise? _reprise(Map<String, dynamic> donnees) {
    final partie = PartieSolitaire.depuis(donnees);
    if (partie == null || partie.gagnee) return null;
    final duree = Duration(milliseconds: donnees['duree'] as int? ?? 0);
    final cartes = partie.tirage == 1 ? '1 carte' : '3 cartes';
    return (
      resume: '$cartes, ${temps(duree)}, ${partie.points} points',
      ecran: (_) => EcranSolitaire(
        partie.tirage,
        reprise: partie,
        duree: duree,
        numero: DepotParties.numero(donnees),
      ),
    );
  }
}
