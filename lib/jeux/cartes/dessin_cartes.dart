/// Dessins originaux des cartes ; couleurs fixes, quel que soit le mode.
library;

import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../ui/pixels.dart';
import 'cartes.dart';

const couleurTapis = Color(0xFF1F7A45);
const couleurCreux = Color(0xFF1A673A);
const couleurBordCreux = Color(0xFF155530);
const _noir = Color(0xFF1B1726);
const _blanc = Color(0xFFFFFFFF);
const _rouge = Color(0xFFD8343F);
const _dosClair = Color(0xFFCB3F63);
const _dosFonce = Color(0xFFA52E4D);

/// « 10 » tient sur neuf colonnes, pour rester lisible sur une petite carte.
const _dix = [
  '.C..CCC.',
  'CC.C...C',
  '.C.C..CC',
  '.C.C.C.C',
  '.C.CC..C',
  '.C.C...C',
  'CCC.CCC.',
];

/// Carte de face.
class PeintreFace extends CustomPainter {
  const PeintreFace(this.carte, {this.milieu = true});

  final Carte carte;

  /// Faux sur une carte en partie recouverte : seul le coin se lit.
  final bool milieu;

  @override
  void paint(Canvas canvas, Size size) {
    _fond(canvas, size, _noir, _blanc);
    final l = size.width;
    // Gros pixels de 2 dès que le coin tient, même sur un petit écran.
    final p = l >= 62 ? 3.0 : (l >= 38 ? 2.0 : 1.0);
    final couleur = carte.rouge ? _rouge : _noir;
    const marge = 3.0;
    if (carte.rang == 10) {
      peindreDessin(canvas, _dix, const Offset(marge, 4), p, couleur);
    } else {
      peindreLettre(canvas, carte.marque, const Offset(marge, 4), p, couleur);
    }
    final enseigne = Dessins.enseignes[carte.enseigne.index];
    peindreDessin(canvas, enseigne, Offset(l - marge - 7 * p, 4), p);

    if (!milieu) return;
    final figure = switch (carte.rang) {
      11 => Dessins.valet,
      12 => Dessins.dame,
      13 => Dessins.roi,
      _ => enseigne,
    };
    final g = max(1, (l / 11).floor()).toDouble();
    final haut = 4 + 7 * p;
    peindreDessin(
      canvas,
      figure,
      Offset(
        ((l - 7 * g) / 2).roundToDouble(),
        (haut + (size.height - haut - figure.length * g) / 2).roundToDouble(),
      ),
      g,
    );
  }

  @override
  bool shouldRepaint(PeintreFace ancien) =>
      ancien.carte != carte || ancien.milieu != milieu;
}

/// Dos en damier.
class PeintreDos extends CustomPainter {
  const PeintreDos();

  @override
  void paint(Canvas canvas, Size size) {
    _fond(canvas, size, _noir, _blanc);
    final dedans = (Offset.zero & size).deflate(5);
    canvas
      ..save()
      ..clipRect(dedans)
      ..drawRect(dedans, Paint()..color = _dosFonce);
    final clair = Paint()
      ..color = _dosClair
      ..isAntiAlias = false;
    for (var y = 0; dedans.top + y * 4 < dedans.bottom; y++) {
      for (var x = y % 2; dedans.left + x * 4 < dedans.right; x += 2) {
        canvas.drawRect(
          Rect.fromLTWH(dedans.left + x * 4, dedans.top + y * 4, 4, 4),
          clair,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PeintreDos ancien) => false;
}

/// Place libre, avec l'enseigne attendue s'il y en a une.
class PeintrePlace extends CustomPainter {
  const PeintrePlace([this.enseigne]);

  final Enseigne? enseigne;

  @override
  void paint(Canvas canvas, Size size) {
    _fond(canvas, size, couleurBordCreux, couleurCreux);
    final e = enseigne;
    if (e == null) return;
    final g = max(1, (size.width / 15).floor()).toDouble();
    canvas.saveLayer(null, Paint()..color = const Color(0x66000000));
    peindreDessin(
      canvas,
      Dessins.enseignes[e.index],
      Offset((size.width - 7 * g) / 2, (size.height - 7 * g) / 2),
      g,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(PeintrePlace ancien) => ancien.enseigne != enseigne;
}

/// Carte aux coins découpés d'un gros pixel, avec un bord de 2.
void _fond(Canvas canvas, Size size, Color bord, Color fond) {
  Path forme(Rect r, double c) => Path()
    ..addPolygon([
      Offset(r.left, r.top + c),
      Offset(r.left + c, r.top + c),
      Offset(r.left + c, r.top),
      Offset(r.right - c, r.top),
      Offset(r.right - c, r.top + c),
      Offset(r.right, r.top + c),
      Offset(r.right, r.bottom - c),
      Offset(r.right - c, r.bottom - c),
      Offset(r.right - c, r.bottom),
      Offset(r.left + c, r.bottom),
      Offset(r.left + c, r.bottom - c),
      Offset(r.left, r.bottom - c),
    ], true);

  final tout = Offset.zero & size;
  canvas
    ..drawPath(forme(tout, 4), Paint()..color = bord)
    ..drawPath(forme(tout.deflate(2), 2), Paint()..color = fond);
}
