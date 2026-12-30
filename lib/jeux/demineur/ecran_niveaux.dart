import 'package:flutter/widgets.dart';

import '../../donnees/depot_parties.dart';
import '../../ui/ecran_depart.dart';
import '../../ui/pixels.dart';
import '../../ui/theme.dart';
import 'ecran_demineur.dart';
import 'regles.dart';

/// Départ du Démineur : reprise, ou choix du niveau.
class EcranNiveaux extends StatelessWidget {
  const EcranNiveaux({super.key});

  static const route = '/demineur';

  static Reprise? _reprise(Map<String, dynamic> donnees) {
    final partie = PartieDemineur.depuis(donnees);
    if (partie == null) return null;
    final duree = Duration(milliseconds: donnees['duree'] as int? ?? 0);
    final s = duree.inSeconds;
    String deux(int n) => n.toString().padLeft(2, '0');
    final mines = partie.minesRestantes;
    return (
      resume:
          '${partie.niveau.nom}, ${deux(s ~/ 60)}:${deux(s % 60)}, '
          '$mines ${mines.abs() > 1 ? 'mines restantes' : 'mine restante'}',
      // Relu à chaque appui : la partie jouée ne sert jamais deux fois.
      ecran: (_) => EcranDemineur(
        partie.niveau,
        reprise: PartieDemineur.depuis(donnees),
        duree: duree,
        numero: DepotParties.numero(donnees),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return EcranDepart(
      jeu: EcranDemineur.jeu,
      titre: 'DÉMINEUR',
      logo: Dessins.demineur,
      couleur: CouleursJeux.demineur,
      reprise: _reprise,
      choix: [
        for (final niveau in Niveau.values)
          (
            nom: niveau.nom,
            detail:
                '${niveau.largeur} × ${niveau.hauteur}, ${niveau.mines} mines',
            ecran: (_) => EcranDemineur(niveau),
          ),
      ],
    );
  }
}
