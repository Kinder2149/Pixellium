/// Victoire : les 52 cartes quittent les places montées en rebondissant et
/// laissent une trace. Un appui l'abrège.
library;

import 'dart:math';

import 'package:flutter/widgets.dart';

import '../cartes/cartes.dart';
import '../cartes/dessin_cartes.dart';

class Cascade extends StatefulWidget {
  const Cascade({super.key, required this.fin});

  /// Appelé une fois, à la fin de l'animation.
  final VoidCallback fin;

  static const duree = Duration(milliseconds: 5400);

  @override
  State<Cascade> createState() => _EtatCascade();
}

class _EtatCascade extends State<Cascade> with SingleTickerProviderStateMixin {
  late final _temps = AnimationController(vsync: this, duration: Cascade.duree);

  @override
  void initState() {
    super.initState();
    _temps
      ..addStatusListener((etat) {
        if (etat == AnimationStatus.completed) widget.fin();
      })
      ..forward();
  }

  @override
  void dispose() {
    _temps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Animation de victoire, toucher pour passer',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _temps.value = 1,
      child: CustomPaint(size: Size.infinite, painter: _Peintre(_temps)),
    ),
  );
}

class _Peintre extends CustomPainter {
  _Peintre(this.temps) : super(repaint: temps);

  final Animation<double> temps;

  /// Secondes entre deux départs, et durée d'une traversée au plus.
  static const _ecart = .07, _vol = 1.6, _pas = 1 / 60;

  @override
  void paint(Canvas canvas, Size size) {
    final maintenant = temps.value * Cascade.duree.inMilliseconds / 1000;
    final l = min(size.width / 8, min(size.height / 6, 72.0)).floorToDouble();
    final carte = Size(l, (l * 1.56).roundToDouble());
    final sol = size.height - carte.height;
    final hasard = Random(7);

    // Les rois d'abord, une enseigne après l'autre.
    for (var i = 0; i < 52; i++) {
      final enseigne = Enseigne.values[i % 4];
      var x = (3 + enseigne.index) * size.width / 7;
      var y = size.height * .1;
      final sens = hasard.nextBool() ? 1 : -1;
      final traversee = .9 + hasard.nextDouble() * (_vol - .9);
      final vx = sens * (sens > 0 ? size.width - x : x + l) / traversee;
      var vy = -size.height * .3 * hasard.nextDouble();
      final age = maintenant - i * _ecart;
      if (age < 0 || age >= traversee) continue;

      final peintre = PeintreFace(Carte.de(13 - i ~/ 4, enseigne));
      void poser() {
        canvas
          ..save()
          ..translate(x, y);
        peintre.paint(canvas, carte);
        canvas.restore();
      }

      for (var n = 0; n * _pas < age; n++) {
        if (n % 6 == 0) poser();
        vy += size.height * 3 * _pas;
        x += vx * _pas;
        y += vy * _pas;
        if (y > sol) {
          y = sol;
          vy = -vy * .8;
        }
      }
      poser();
    }
  }

  @override
  bool shouldRepaint(_Peintre ancien) => false;
}
