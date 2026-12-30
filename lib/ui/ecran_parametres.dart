import 'package:flutter/widgets.dart';

import '../donnees/depot_reglages.dart';
import 'pixels.dart';
import 'theme.dart';

/// Version affichée ; un test la compare à pubspec.yaml.
const versionPixelium = '0.1.0';

class EcranParametres extends StatelessWidget {
  const EcranParametres({super.key});

  static const route = '/parametres';

  @override
  Widget build(BuildContext context) {
    final palette = Palette.de(context);
    final reglages = Reglages.de(context);
    return FondPixelium(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Entete('PARAMÈTRES'),
          const SizedBox(height: 14),
          Text(
            'Apparence',
            textAlign: TextAlign.left,
            style: TextStyle(color: palette.texte, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _Choix(
            libelles: const ['Téléphone', 'Sombre', 'Clair'],
            choisi: reglages.apparence.index,
            action: (i) => reglages.choisirApparence(Apparence.values[i]),
          ),
          const SizedBox(height: 22),
          Text(
            'Sons',
            textAlign: TextAlign.left,
            style: TextStyle(color: palette.texte, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _Choix(
            libelles: const ['Activés', 'Coupés'],
            choisi: reglages.sons ? 0 : 1,
            action: (i) => reglages.choisirSons(i == 0),
          ),
          const SizedBox(height: 22),
          Text(
            'Solitaire : cartes tirées',
            textAlign: TextAlign.left,
            style: TextStyle(color: palette.texte, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _Choix(
            libelles: const ['1 carte', '3 cartes'],
            choisi: reglages.cartesTirees == 1 ? 0 : 1,
            action: (i) => reglages.choisirCartesTirees(i == 0 ? 1 : 3),
          ),
          const SizedBox(height: 34),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pushNamed(EcranMentions.route),
            child: Semantics(
              button: true,
              child: const LigneBoite('Mentions légales', '›'),
            ),
          ),
          const SizedBox(height: 8),
          const LigneBoite('Version', versionPixelium),
        ],
      ),
    );
  }
}

class EcranMentions extends StatelessWidget {
  const EcranMentions({super.key});

  static const route = '/mentions';

  static const paragraphes = [
    ('Application', 'Pixelium, version $versionPixelium. Jeux classiques.'),
    (
      'Vie privée',
      "Ni compte ni connexion : l'application ne demande pas l'accès à "
          "Internet et n'envoie rien. Les réglages sont gardés sur le "
          'téléphone ; désinstaller l\'application peut les effacer.',
    ),
    ('Dessins', 'Les dessins et logos de Pixelium sont originaux.'),
    (
      'Sons',
      'Les quatre bruitages (carte posée, case ouverte, mine, victoire) ont '
          'été créés pour Pixelium par synthèse. Ils ne reprennent aucun son '
          'existant et sont libres de droits de tiers.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = Palette.de(context);
    return FondPixelium(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Entete('MENTIONS LÉGALES'),
          const SizedBox(height: 14),
          for (final (titre, texte) in paragraphes) ...[
            Text(
              titre,
              textAlign: TextAlign.left,
              style: TextStyle(
                color: palette.texte,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(texte, textAlign: TextAlign.left),
            const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }
}

/// Flèche de retour et titre en gros pixels, centré.
class Entete extends StatelessWidget {
  const Entete(this.titre, {super.key});

  final String titre;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.de(context);
    return Row(
      children: [
        BoutonPixel(
          nom: 'Retour',
          alignement: Alignment.centerLeft,
          action: () => Navigator.of(context).maybePop(),
          child: DessinPixel(
            Dessins.retour,
            pixel: 3,
            couleur: palette.doux,
            nom: 'Retour',
          ),
        ),
        Expanded(
          child: Center(
            child: TextePixel(
              titre,
              pixel: 3,
              couleur: palette.titre,
              ombre: palette.ombre,
            ),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

/// Choix unique : côte à côte, ou empilé si un libellé ne tient pas.
class _Choix extends StatelessWidget {
  const _Choix({
    required this.libelles,
    required this.choisi,
    required this.action,
  });

  final List<String> libelles;
  final int choisi;
  final ValueChanged<int> action;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.de(context);
    final style = DefaultTextStyle.of(context).style;
    final echelle = MediaQuery.textScalerOf(context);

    Widget option(int i) => Semantics(
      button: true,
      selected: i == choisi,
      inMutuallyExclusiveGroup: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => action(i),
        child: ColoredBox(
          color: i == choisi ? palette.titre : palette.bandeau,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
            child: Text(
              libelles[i],
              style: TextStyle(
                color: i == choisi ? palette.fond : palette.doux,
                fontWeight: i == choisi ? FontWeight.bold : null,
              ),
            ),
          ),
        ),
      ),
    );

    // Pas de LayoutBuilder ici : le fond commun mesure la hauteur des écrans.
    // Largeur disponible : l'écran moins les marges du fond et du cadre.
    final marges = MediaQuery.paddingOf(context).horizontal + 36 + 8;
    final largeur =
        (MediaQuery.sizeOf(context).width - marges) / libelles.length - 4;
    final tient = libelles.every((libelle) {
      final mesure = TextPainter(
        text: TextSpan(
          text: libelle,
          style: style.copyWith(fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
        textScaler: echelle,
      )..layout();
      final large = mesure.width;
      mesure.dispose();
      return large <= largeur;
    });
    final options = [for (var i = 0; i < libelles.length; i++) option(i)];

    return ColoredBox(
      color: palette.bandeau,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: tient
            ? Row(children: [for (final o in options) Expanded(child: o)])
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: options,
              ),
      ),
    );
  }
}

class LigneBoite extends StatelessWidget {
  const LigneBoite(this.nom, this.valeur, {super.key});

  final String nom, valeur;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.de(context);
    return ColoredBox(
      color: palette.bandeau,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(
              nom,
              style: TextStyle(
                color: palette.texte,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(valeur),
          ],
        ),
      ),
    );
  }
}
