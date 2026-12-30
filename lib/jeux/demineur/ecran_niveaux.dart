import 'package:flutter/widgets.dart';

import '../../ui/ecran_parametres.dart';
import '../../ui/pixels.dart';
import '../../ui/theme.dart';
import 'ecran_demineur.dart';
import 'regles.dart';

/// Choix du niveau. Écran de l'app : il suit le mode sombre ou clair.
class EcranNiveaux extends StatelessWidget {
  const EcranNiveaux({super.key});

  static const route = '/demineur';

  @override
  Widget build(BuildContext context) {
    return FondPixelium(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Entete('DÉMINEUR'),
          const SizedBox(height: 16),
          Center(
            child: DessinPixel(
              // La bombe prend la couleur du jeu, lisible sur les deux fonds.
              [for (final l in Dessins.demineur) l.replaceAll('K', 'C')],
              pixel: 8,
              couleur: CouleursJeux.demineur,
              nom: 'Démineur',
            ),
          ),
          const SizedBox(height: 34),
          const Text('Nouvelle partie'),
          const SizedBox(height: 8),
          for (final niveau in Niveau.values) ...[
            Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).push(
                  PageRouteBuilder<void>(
                    pageBuilder: (_, _, _) => EcranDemineur(niveau),
                  ),
                ),
                child: LigneBoite(
                  niveau.nom,
                  '${niveau.largeur} × ${niveau.hauteur}, '
                  '${niveau.mines} mines',
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
