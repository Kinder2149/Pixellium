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
}

/// Lettrage 5 x 7. N'ajouter que les lettres réellement affichées.
const _lettres = <String, String>{
  'A': '01110 10001 10001 11111 10001 10001 10001',
  'D': '11110 10001 10001 10001 10001 10001 11110',
  'E': '11111 10000 10000 11110 10000 10000 11111',
  'I': '111 010 010 010 010 010 111',
  'L': '10000 10000 10000 10000 10000 10000 11111',
  'M': '10001 11011 10101 10101 10001 10001 10001',
  'N': '10001 11001 10101 10011 10001 10001 10001',
  'O': '01110 10001 10001 10001 10001 10001 01110',
  'P': '11110 10001 10001 11110 10000 10000 10000',
  'R': '11110 10001 10001 11110 10100 10010 10001',
  'S': '01111 10000 10000 01110 00001 00001 11110',
  'T': '11111 00100 00100 00100 00100 00100 00100',
  'U': '10001 10001 10001 10001 10001 10001 01110',
  'X': '10001 10001 01010 00100 01010 10001 10001',
  ' ': '000 000 000 000 000 000 000',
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
  void paint(Canvas canvas, Size size) {
    final p = size.width / grille.first.length;
    final pinceau = Paint()..isAntiAlias = false;
    for (var y = 0; y < grille.length; y++) {
      for (var x = 0; x < grille[y].length; x++) {
        final c = grille[y][x];
        if (c == '.') continue;
        pinceau.color = _couleurs[c] ?? couleur!;
        canvas.drawRect(Rect.fromLTWH(x * p, y * p, p, p), pinceau);
      }
    }
  }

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
      final lignes = _lettres[lettre == 'É' ? 'E' : lettre]!.split(' ');
      for (var y = 0; y < lignes.length; y++) {
        for (var i = 0; i < lignes[y].length; i++) {
          if (lignes[y][i] == '1') _points.add(Offset(x + i + 0.0, y + 2.0));
        }
      }
      if (lettre == 'É') {
        _points
          ..add(Offset(x + 3, 0))
          ..add(Offset(x + 2, 0));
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
