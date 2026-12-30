import 'package:flutter/widgets.dart';

import '../../ui/ecran_depart.dart';
import '../../ui/pixels.dart';
import '../../ui/theme.dart';
import 'ecran_solitaire.dart';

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
      // La partie n'est pas encore gardée (étape 7).
      reprise: (_) => null,
    );
  }
}
