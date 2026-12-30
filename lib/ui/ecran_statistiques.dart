import 'package:flutter/widgets.dart';

import '../donnees/depot_statistiques.dart';
import '../jeux/demineur/ecran_demineur.dart';
import '../jeux/demineur/regles.dart';
import '../jeux/solitaire/ecran_solitaire.dart';
import 'ecran_parametres.dart';
import 'pixels.dart';
import 'theme.dart';

/// Parties jouées, gagnées et meilleurs résultats de chaque jeu.
class EcranStatistiques extends StatefulWidget {
  const EcranStatistiques({super.key});

  static const route = '/statistiques';

  @override
  State<EcranStatistiques> createState() => _EtatStatistiques();
}

class _EtatStatistiques extends State<EcranStatistiques> {
  static const _depot = DepotStatistiques();

  late final _lecture = (
    _depot.lire(EcranSolitaire.jeu),
    _depot.lire(EcranDemineur.jeu),
  ).wait;

  static String _temps(Duration? d) {
    if (d == null) return 'aucun';
    String deux(int n) => n.toString().padLeft(2, '0');
    return '${deux(d.inSeconds ~/ 60)}:${deux(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    return FondPixelium(
      child: FutureBuilder(
        future: _lecture,
        builder: (context, lu) {
          final chiffres = lu.data;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Entete('STATISTIQUES'),
              const SizedBox(height: 14),
              if (chiffres != null) ...[
                _Jeu(
                  key: const Key('stats_solitaire'),
                  nom: 'SOLITAIRE',
                  logo: Dessins.solitaire,
                  couleur: CouleursJeux.solitaire,
                  chiffres: chiffres.$1,
                  meilleurs: [
                    (
                      'Meilleur score, 1 carte',
                      '${chiffres.$1.scores['1'] ?? 'aucun'}',
                    ),
                    (
                      'Meilleur score, 3 cartes',
                      '${chiffres.$1.scores['3'] ?? 'aucun'}',
                    ),
                  ],
                ),
                _Jeu(
                  key: const Key('stats_demineur'),
                  nom: 'DÉMINEUR',
                  logo: Dessins.demineur,
                  couleur: CouleursJeux.demineur,
                  chiffres: chiffres.$2,
                  meilleurs: [
                    for (final niveau in Niveau.values)
                      (
                        'Record ${niveau.nom}',
                        _temps(chiffres.$2.records[niveau.name]),
                      ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Carte du jeu avec son pourcentage de victoires, puis ses chiffres.
class _Jeu extends StatelessWidget {
  const _Jeu({
    super.key,
    required this.nom,
    required this.logo,
    required this.couleur,
    required this.chiffres,
    required this.meilleurs,
  });

  final String nom;
  final List<String> logo;
  final Color couleur;
  final Statistiques chiffres;
  final List<(String, String)> meilleurs;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.de(context);
    final (:jouees, :gagnees, records: _, scores: _) = chiffres;
    final part = jouees == 0 ? 0 : (100 * gagnees / jouees).round();

    Widget grosPixels(String mot, double pixel) => TextePixel(
      mot,
      pixel: pixel,
      couleur: const Color(0xFFFFFFFF),
      ombre: const Color(0x73000000),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlocPixel(
          couleur: couleur,
          hauteur: 76,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                ExcludeSemantics(child: DessinPixel(logo, pixel: 3, nom: nom)),
                const SizedBox(width: 14),
                Expanded(
                  child: SizedBox(
                    height: 20,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: grosPixels(nom, 2),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(height: 30, child: grosPixels('$part%', 3)),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 10, 6, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (libelle, valeur) in [
                ('Jouées', '$jouees'),
                ('Gagnées', '$gagnees'),
                ...meilleurs,
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Text(libelle),
                      Text(
                        valeur,
                        style: TextStyle(
                          color: palette.texte,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
