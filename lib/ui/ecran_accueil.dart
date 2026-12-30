import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pixels.dart';
import 'theme.dart';

class EcranAccueil extends StatelessWidget {
  const EcranAccueil({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = Palette.de(context);
    final clairSurFond = palette.luminosite == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (clairSurFond
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
              .copyWith(
                statusBarColor: const Color(0x00000000),
                systemNavigationBarColor: palette.fond,
              ),
      child: ColoredBox(
        color: palette.fond,
        child: DefaultTextStyle(
          style: TextStyle(
            fontFamily: 'Roboto',
            color: palette.doux,
            fontSize: 15,
          ),
          textAlign: TextAlign.center,
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: _Contenu(palette),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Contenu extends StatelessWidget {
  const _Contenu(this.palette);

  final Palette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Les statistiques et les paramètres s'ouvriront aux étapes 2 et 5.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            DessinPixel(
              Dessins.statistiques,
              pixel: 2,
              couleur: palette.doux,
              nom: 'Statistiques',
            ),
            DessinPixel(
              Dessins.reglages,
              pixel: 2,
              couleur: palette.doux,
              nom: 'Paramètres',
            ),
          ],
        ),
        const SizedBox(height: 22),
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
        const IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _BlocJeu(
                  nom: 'SOLITAIRE',
                  logo: Dessins.solitaire,
                  couleur: CouleursJeux.solitaire,
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: _BlocJeu(
                  nom: 'DÉMINEUR',
                  logo: Dessins.demineur,
                  couleur: CouleursJeux.demineur,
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
    return ClipPath(
      clipper: const _CoinsPixel(),
      child: CustomPaint(
        painter: _Relief(couleur),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 142),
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
        ),
      ),
    );
  }
}

class _CoinsPixel extends CustomClipper<Path> {
  const _CoinsPixel();

  @override
  Path getClip(Size size) {
    final l = size.width, h = size.height;
    return Path()..addPolygon([
      const Offset(0, 12),
      const Offset(4, 12),
      const Offset(4, 4),
      const Offset(12, 4),
      const Offset(12, 0),
      Offset(l - 12, 0),
      Offset(l - 12, 4),
      Offset(l - 4, 4),
      Offset(l - 4, 12),
      Offset(l, 12),
      Offset(l, h - 12),
      Offset(l - 4, h - 12),
      Offset(l - 4, h - 4),
      Offset(l - 12, h - 4),
      Offset(l - 12, h),
      Offset(12, h),
      Offset(12, h - 4),
      Offset(4, h - 4),
      Offset(4, h - 12),
      Offset(0, h - 12),
    ], true);
  }

  @override
  bool shouldReclip(_CoinsPixel ancien) => false;
}

/// Fond du bloc : liseré clair en haut, ombre en bas.
class _Relief extends CustomPainter {
  _Relief(this.couleur);

  final Color couleur;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = couleur)
      ..drawRect(
        Rect.fromLTWH(0, 0, size.width, 4),
        Paint()..color = const Color(0x47FFFFFF),
      )
      ..drawRect(
        Rect.fromLTWH(0, size.height - 8, size.width, 8),
        Paint()..color = const Color(0x47000000),
      );
  }

  @override
  bool shouldRepaint(_Relief ancien) => ancien.couleur != couleur;
}
