import 'package:flutter/widgets.dart';

/// Dessins originaux et lettrage maison en gros pixels.

const _couleurs = <String, Color>{
  'K': Color(0xFF1B1726),
  'W': Color(0xFFFFFFFF),
  'R': Color(0xFFD8343F),
  'Y': Color(0xFFFFD23F),
  'D': Color(0xFF6D7488),
};

/// Un caractère = un gros pixel ; « . » est vide, « C » prend la couleur donnée.
abstract final class Dessins {
  static const solitaire = [
    '..KKKKKKKK......',
    '.KWWWWWWWWK.....',
    '.KWRWWWWWWK.....',
    '.KWWWWWWKKKKKKK.',
    '.KWWWWWKWWWWWWWK',
    '.KWWWWWKWKWWWWWK',
    '.KWWWWWKWWWWWWWK',
    '.KWWWWWKWWRWRWWK',
    '.KWWWWWKWRRRRRWK',
    '.KWWWWWKWRRRRRWK',
    '.KWWWWWKWWRRRWWK',
    '.KWWWWWKWWWRWWWK',
    '..KKKKKKWWWWWWWK',
    '.......KWWWWWKWK',
    '.......KWWWWWWWK',
    '........KKKKKKK.',
  ];

  static const demineur = [
    '...........YY...',
    '..........K..Y..',
    '.........K....R.',
    '.......KKK......',
    '.....KKKKKKK....',
    '....KKKKKKKKK...',
    '...KKWWKKKKKKK..',
    '...KKWWKKKKKKK..',
    '..KKKKKKKKKKKKK.',
    '..KKKKKKKKKKKKK.',
    '..KKKKKKKKKKKKK.',
    '...KKKKKKKKKKK..',
    '...KKKKKKKKKDK..',
    '....KKKKKKDKK...',
    '.....KKKKKKK....',
    '.......KKK......',
  ];

  static const reglages = [
    '.....CC.....',
    '.CC.CCCC.CC.',
    '.CCCCCCCCCC.',
    '..CCCCCCCC..',
    '.CCCC..CCCC.',
    'CCCC....CCCC',
    'CCCC....CCCC',
    '.CCCC..CCCC.',
    '..CCCCCCCC..',
    '.CCCCCCCCCC.',
    '.CC.CCCC.CC.',
    '.....CC.....',
  ];

  static const retour = [
    '....CC',
    '..CCC.',
    'CCCC..',
    'CCCC..',
    '..CCC.',
    '....CC',
  ];

  static const statistiques = [
    '.........CCC',
    '.........CCC',
    '.........CCC',
    '.........CCC',
    '....CCC..CCC',
    '....CCC..CCC',
    '....CCC..CCC',
    '....CCC..CCC',
    'CCC.CCC..CCC',
    'CCC.CCC..CCC',
    'CCC.CCC..CCC',
    'CCC.CCC..CCC',
  ];

  static const tete = [
    '.YYYYYYYYYY.',
    'YYYYYYYYYYYY',
    'YYYYYYYYYYYY',
    'YYKKYYYYKKYY',
    'YYKKYYYYKKYY',
    'YYYYYYYYYYYY',
    'YYYYYYYYYYYY',
    'YYKYYYYYYKYY',
    'YYYKKKKKKYYY',
    'YYYYYYYYYYYY',
    'YYYYYYYYYYYY',
    '.YYYYYYYYYY.',
  ];

  static const teteGagne = [
    '.YYYYYYYYYY.',
    'YYYYYYYYYYYY',
    'YYYYYYYYYYYY',
    'KKKKKKKKKKKK',
    'YKKKKYYKKKKY',
    'YYKKYYYYKKYY',
    'YYYYYYYYYYYY',
    'YYKYYYYYYKYY',
    'YYYKKKKKKYYY',
    'YYYYYYYYYYYY',
    'YYYYYYYYYYYY',
    '.YYYYYYYYYY.',
  ];

  static const tetePerdu = [
    '.YYYYYYYYYY.',
    'YYYYYYYYYYYY',
    'YKYKYYYYKYKY',
    'YYKYYYYYYKYY',
    'YKYKYYYYKYKY',
    'YYYYYYYYYYYY',
    'YYYYYYYYYYYY',
    'YYYYYYYYYYYY',
    'YYYKKKKKKYYY',
    'YYKYYYYYYKYY',
    'YYYYYYYYYYYY',
    '.YYYYYYYYYY.',
  ];

  static const drapeau = [
    '...RK..',
    '.RRRK..',
    'RRRRK..',
    '..RRK..',
    '....K..',
    '...KKK.',
    '.KKKKKK',
  ];

  static const mine = [
    '...K...',
    '.KKKKK.',
    '.KWKKK.',
    'KKKKKKK',
    '.KKKKK.',
    '.KKKKK.',
    '...K...',
  ];

  static const croix = [
    'R.....R',
    '.R...R.',
    '..R.R..',
    '...R...',
    '..R.R..',
    '.R...R.',
    'R.....R',
  ];

  static const annuler = [
    '...C......',
    '..CC......',
    '.CCCCCCC..',
    '..CC....C.',
    '...C....C.',
    '........C.',
    '....CCCC..',
  ];

  static const coeur = [
    '.R...R.',
    'RRR.RRR',
    'RRRRRRR',
    'RRRRRRR',
    '.RRRRR.',
    '..RRR..',
    '...R...',
  ];

  static const pique = [
    '...K...',
    '..KKK..',
    '.KKKKK.',
    'KKKKKKK',
    'KKKKKKK',
    '...K...',
    '..KKK..',
  ];

  static const carreau = [
    '...R...',
    '..RRR..',
    '.RRRRR.',
    'RRRRRRR',
    '.RRRRR.',
    '..RRR..',
    '...R...',
  ];

  static const trefle = [
    '..KKK..',
    '..KKK..',
    'KK.K.KK',
    'KKKKKKK',
    'KK.K.KK',
    '...K...',
    '..KKK..',
  ];

  static const roi = [
    'Y..Y..Y',
    'YY.Y.YY',
    'YYYYYYY',
    'YRYYYRY',
    'YYYYYYY',
  ];

  static const dame = [
    '...Y...',
    '.Y.Y.Y.',
    '.YYYYY.',
    '..YRY..',
    '..YYY..',
  ];

  static const valet = [
    '....RR.',
    '.KKKR..',
    'KKKKKK.',
    'KKKKKKK',
    'YYYYYYY',
  ];

  /// Dans l'ordre des enseignes des cartes.
  static const enseignes = [coeur, pique, carreau, trefle];
}

/// Peint un dessin, son coin haut gauche en [origine].
void peindreDessin(
  Canvas canvas,
  List<String> grille,
  Offset origine,
  double p, [
  Color? couleur,
]) {
  final pinceau = Paint()..isAntiAlias = false;
  for (var y = 0; y < grille.length; y++) {
    for (var x = 0; x < grille[y].length; x++) {
      final c = grille[y][x];
      if (c == '.') continue;
      pinceau.color = _couleurs[c] ?? couleur!;
      canvas.drawRect(
        Rect.fromLTWH(origine.dx + x * p, origine.dy + y * p, p, p),
        pinceau,
      );
    }
  }
}

/// Peint une lettre sans ombre ni accent, son coin haut gauche en [origine].
void peindreLettre(
  Canvas canvas,
  String lettre,
  Offset origine,
  double p,
  Color couleur,
) => peindreDessin(
  canvas,
  [
    for (final l in _lettres[lettre]!.split(' '))
      l.replaceAll('0', '.').replaceAll('1', 'C'),
  ],
  origine,
  p,
  couleur,
);

/// Lettrage 5 x 7. N'ajouter que les lettres réellement affichées.
const _lettres = <String, String>{
  'A': '01110 10001 10001 11111 10001 10001 10001',
  'C': '01111 10000 10000 10000 10000 10000 01111',
  'D': '11110 10001 10001 10001 10001 10001 11110',
  'E': '11111 10000 10000 11110 10000 10000 11111',
  'G': '01111 10000 10000 10111 10001 10001 01111',
  'I': '111 010 010 010 010 010 111',
  'L': '10000 10000 10000 10000 10000 10000 11111',
  'M': '10001 11011 10101 10101 10001 10001 10001',
  'N': '10001 11001 10101 10011 10001 10001 10001',
  'O': '01110 10001 10001 10001 10001 10001 01110',
  'P': '11110 10001 10001 11110 10000 10000 10000',
  'Q': '01110 10001 10001 10001 10101 10010 01101',
  'R': '11110 10001 10001 11110 10100 10010 10001',
  'S': '01111 10000 10000 01110 00001 00001 11110',
  'T': '11111 00100 00100 00100 00100 00100 00100',
  'U': '10001 10001 10001 10001 10001 10001 01110',
  'V': '10001 10001 10001 10001 10001 01010 00100',
  'X': '10001 10001 01010 00100 01010 10001 10001',
  ' ': '000 000 000 000 000 000 000',
  '%': '11001 11001 00010 00100 01000 10011 10011',
  '-': '00000 00000 00000 11111 00000 00000 00000',
  '0': '01110 10001 10011 10101 11001 10001 01110',
  '1': '00100 01100 00100 00100 00100 00100 01110',
  '2': '01110 10001 00001 00110 01000 10000 11111',
  '3': '11110 00001 00001 01110 00001 00001 11110',
  '4': '00010 00110 01010 10010 11111 00010 00010',
  '5': '11111 10000 11110 00001 00001 10001 01110',
  '6': '01110 10000 10000 11110 10001 10001 01110',
  '7': '11111 00001 00010 00100 01000 01000 01000',
  '8': '01110 10001 10001 01110 10001 10001 01110',
  '9': '01110 10001 10001 01111 00001 00001 01110',
  ':': '0 0 1 0 1 0 0',
};

class DessinPixel extends StatelessWidget {
  const DessinPixel(
    this.grille, {
    super.key,
    required this.pixel,
    this.couleur,
    required this.nom,
  });

  final List<String> grille;
  final double pixel;
  final Color? couleur;
  final String nom;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: nom,
      image: true,
      child: CustomPaint(
        size: Size(grille.first.length * pixel, grille.length * pixel),
        painter: _PeintreDessin(grille, couleur),
      ),
    );
  }
}

class _PeintreDessin extends CustomPainter {
  _PeintreDessin(this.grille, this.couleur);

  final List<String> grille;
  final Color? couleur;

  @override
  void paint(Canvas canvas, Size size) => peindreDessin(
    canvas,
    grille,
    Offset.zero,
    size.width / grille.first.length,
    couleur,
  );

  @override
  bool shouldRepaint(_PeintreDessin ancien) =>
      ancien.grille != grille || ancien.couleur != couleur;
}

/// Mot en gros pixels avec ombre décalée ; rétrécit s'il manque de place.
class TextePixel extends StatelessWidget {
  const TextePixel(
    this.mot, {
    super.key,
    required this.pixel,
    required this.couleur,
    required this.ombre,
  });

  final String mot;
  final double pixel;
  final Color couleur, ombre;

  @override
  Widget build(BuildContext context) {
    final peintre = _PeintreTexte(mot, couleur, ombre);
    return Semantics(
      label: mot,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: CustomPaint(
          size: Size(peintre.colonnes * pixel, 10 * pixel),
          painter: peintre,
        ),
      ),
    );
  }
}

class _PeintreTexte extends CustomPainter {
  _PeintreTexte(this.mot, this.couleur, this.ombre) {
    var x = 0;
    for (final lettre in mot.split('')) {
      // Deux lignes libres au-dessus des lettres, pour l'accent.
      final accent = 'ÉÈ'.contains(lettre);
      final lignes = _lettres[accent ? 'E' : lettre]!.split(' ');
      for (var y = 0; y < lignes.length; y++) {
        for (var i = 0; i < lignes[y].length; i++) {
          if (lignes[y][i] == '1') _points.add(Offset(x + i + 0.0, y + 2.0));
        }
      }
      if (accent) {
        final debut = lettre == 'É' ? 2 : 1;
        _points
          ..add(Offset(x + debut + 0.0, 0))
          ..add(Offset(x + debut + 1.0, 0));
      }
      x += lignes.first.length + 1;
    }
    colonnes = x;
  }

  final String mot;
  final Color couleur, ombre;
  final _points = <Offset>[];
  late final int colonnes;

  @override
  void paint(Canvas canvas, Size size) {
    final p = size.width / colonnes;
    void pose(Color c, double decalage) {
      final pinceau = Paint()
        ..color = c
        ..isAntiAlias = false;
      for (final point in _points) {
        canvas.drawRect(
          Rect.fromLTWH(
            (point.dx + decalage) * p,
            (point.dy + decalage) * p,
            p,
            p,
          ),
          pinceau,
        );
      }
    }

    pose(ombre, .5);
    pose(couleur, 0);
  }

  @override
  bool shouldRepaint(_PeintreTexte ancien) =>
      ancien.mot != mot || ancien.couleur != couleur || ancien.ombre != ombre;
}

/// Zone d'appui d'au moins 48 points autour d'un dessin.
class BoutonPixel extends StatelessWidget {
  const BoutonPixel({
    super.key,
    required this.nom,
    required this.action,
    required this.child,
    this.alignement = Alignment.center,
  });

  final String nom;
  final VoidCallback action;
  final Widget child;
  final Alignment alignement;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: nom,
      excludeSemantics: true,
      onTap: action,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: action,
        child: SizedBox.square(
          dimension: 48,
          child: Align(alignment: alignement, child: child),
        ),
      ),
    );
  }
}

/// Bloc de couleur en relief, aux coins découpés en marches de pixels.
class BlocPixel extends StatelessWidget {
  const BlocPixel({
    super.key,
    required this.couleur,
    required this.hauteur,
    required this.child,
  });

  final Color couleur;

  /// Hauteur minimale.
  final double hauteur;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const _CoinsPixel(),
      child: CustomPaint(
        painter: _Relief(couleur),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: hauteur),
          child: child,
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
