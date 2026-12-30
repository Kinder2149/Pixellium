import 'package:flutter/widgets.dart';

import '../jeux/demineur/ecran_niveaux.dart';
import '../jeux/solitaire/depart_solitaire.dart';
import 'ecran_parametres.dart';
import 'ecran_statistiques.dart';
import 'pixels.dart';
import 'theme.dart';

class EcranAccueil extends StatelessWidget {
  const EcranAccueil({super.key});

  @override
  Widget build(BuildContext context) =>
      FondPixelium(child: _Contenu(Palette.de(context)));
}

class _Contenu extends StatelessWidget {
  const _Contenu(this.palette);

  final Palette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            BoutonPixel(
              nom: 'Statistiques',
              alignement: Alignment.topLeft,
              action: () =>
                  Navigator.of(context).pushNamed(EcranStatistiques.route),
              child: DessinPixel(
                Dessins.statistiques,
                pixel: 2,
                couleur: palette.doux,
                nom: 'Statistiques',
              ),
            ),
            BoutonPixel(
              nom: 'Paramètres',
              alignement: Alignment.topRight,
              action: () =>
                  Navigator.of(context).pushNamed(EcranParametres.route),
              child: DessinPixel(
                Dessins.reglages,
                pixel: 2,
                couleur: palette.doux,
                nom: 'Paramètres',
              ),
            ),
          ],
        ),
        Center(
          child: TextePixel(
            'PIXELIUM',
            pixel: 6,
            couleur: palette.titre,
            ombre: palette.ombre,
          ),
        ),
        const SizedBox(height: 8),
        const Text('Choisis ton jeu'),
        const SizedBox(height: 24),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context)
                        .pushNamed(DepartSolitaire.route),
                    child: const _BlocJeu(
                      nom: 'SOLITAIRE',
                      logo: Dessins.solitaire,
                      couleur: CouleursJeux.solitaire,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Semantics(
                  button: true,
                  child: GestureDetector(
                    onTap: () =>
                        Navigator.of(context).pushNamed(EcranNiveaux.route),
                    child: const _BlocJeu(
                      nom: 'DÉMINEUR',
                      logo: Dessins.demineur,
                      couleur: CouleursJeux.demineur,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        const SizedBox(height: 14),
        ColoredBox(
          color: palette.bandeau,
          child: const Padding(
            padding: EdgeInsets.all(11),
            child: Text(
              "D'autres jeux arrivent",
              style: TextStyle(fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}

/// Bloc d'un jeu, aux coins découpés en marches de pixels.
class _BlocJeu extends StatelessWidget {
  const _BlocJeu({
    required this.nom,
    required this.logo,
    required this.couleur,
  });

  final String nom;
  final List<String> logo;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    return BlocPixel(
      couleur: couleur,
      hauteur: 142,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Le nom écrit sous le dessin suffit au lecteur d'écran.
            ExcludeSemantics(child: DessinPixel(logo, pixel: 4, nom: nom)),
            const SizedBox(height: 14),
            // Hauteur fixe : IntrinsicHeight ne mesure pas un CustomPaint
            // rétréci.
            SizedBox(
              height: 20,
              child: TextePixel(
                nom,
                pixel: 2,
                couleur: const Color(0xFFFFFFFF),
                ombre: const Color(0x73000000),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
