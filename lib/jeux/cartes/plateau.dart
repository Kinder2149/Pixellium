/// Table de cartes : places, étalement des piles et gestes (glisser, appui).
/// Ne connaît aucune règle : le jeu dit ce qui se prend et se pose.
library;

import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'cartes.dart';
import 'dessin_cartes.dart';

enum Etalement {
  /// Cartes empilées.
  aucun,

  /// Vers le bas, resserré si la colonne est longue.
  bas,

  /// Vers la droite, pour les dernières cartes retournées.
  droite,
}

/// Où se trouve une pile : colonne et rangée (0 en haut, 1 le reste).
class Place {
  const Place(
    this.colonne,
    this.rangee, {
    this.etalement = Etalement.aucun,
    this.montrees = 1,
    this.enseigne,
  });

  final int colonne, rangee;
  final Etalement etalement;

  /// Nombre de cartes décalées, avec [Etalement.droite].
  final int montrees;

  /// Marque de la place libre.
  final Enseigne? enseigne;
}

class PlateauCartes extends StatefulWidget {
  const PlateauCartes({
    super.key,
    required this.colonnes,
    required this.piles,
    required this.places,
    required this.version,
    required this.peutPrendre,
    required this.peutPoser,
    required this.poser,
    required this.appui,
  });

  final int colonnes;
  final List<Pile> piles;
  final List<Place> places;

  /// Change à chaque modification des piles.
  final int version;

  /// Les cartes de [index] jusqu'au dessus peuvent-elles être emportées ?
  final bool Function(int pile, int index) peutPrendre;
  final bool Function(int de, int index, int vers) peutPoser;
  final void Function(int de, int index, int vers) poser;

  /// Appui sur une carte, ou sur une place libre ([index] nul).
  final void Function(int pile, int? index) appui;

  static const duree = Duration(milliseconds: 150);

  @override
  State<PlateauCartes> createState() => _EtatPlateau();
}

/// Mesures du plateau pour une taille donnée.
class _Mesures {
  _Mesures(Size taille, this.widget) {
    final n = widget.colonnes;
    ecart = max(3, (taille.width * .01).roundToDouble());
    // La hauteur compte aussi, pour un téléphone tenu en largeur.
    largeur = [
      (taille.width - ecart * (n - 1)) / n,
      taille.height / 5.5,
      72.0,
    ].reduce(min).floorToDouble();
    hauteur = (largeur * 1.56).roundToDouble();
    gauche = ((taille.width - n * largeur - (n - 1) * ecart) / 2)
        .floorToDouble();
    bas = taille.height;

    for (var i = 0; i < widget.piles.length; i++) {
      final pile = widget.piles[i];
      final place = widget.places[i];
      final origine = this.place(i).topLeft;
      final positions = <Offset>[];
      switch (place.etalement) {
        case Etalement.aucun:
          positions.addAll(List.filled(pile.longueur, origine));
        case Etalement.droite:
          final premiere = max(0, pile.longueur - place.montrees);
          for (var c = 0; c < pile.longueur; c++) {
            final rang = max(0, c - premiere);
            positions.add(origine.translate(rang * largeur * .4, 0));
          }
        case Etalement.bas:
          final cachee = hauteur * .14, visible = hauteur * .36;
          var total = 0.0;
          for (var c = 0; c < pile.longueur - 1; c++) {
            total += c < pile.cachees ? cachee : visible;
          }
          final dispo = bas - origine.dy - hauteur;
          final serre = total > dispo ? max(0, dispo) / total : 1.0;
          var y = origine.dy;
          for (var c = 0; c < pile.longueur; c++) {
            positions.add(Offset(origine.dx, y));
            y += (c < pile.cachees ? cachee : visible) * serre;
          }
      }
      cartes.add(positions);
    }
  }

  final PlateauCartes widget;
  late final double ecart, largeur, hauteur, gauche, bas;
  final cartes = <List<Offset>>[];

  Size get carte => Size(largeur, hauteur);

  Rect place(int pile) {
    final p = widget.places[pile];
    return Offset(
          gauche + p.colonne * (largeur + ecart),
          p.rangee * (hauteur + ecart * 5),
        ) &
        carte;
  }

  /// Zone qui reçoit une carte lâchée ; une colonne va jusqu'en bas.
  Rect zone(int pile) {
    final r = place(pile);
    if (widget.places[pile].etalement == Etalement.bas) {
      return Rect.fromLTRB(r.left, r.top, r.right, max(r.bottom, bas));
    }
    return cartes[pile].isEmpty ? r : cartes[pile].last & carte;
  }

  /// La carte ou la place libre sous le doigt.
  (int, int?)? sous(Offset point) {
    for (var i = 0; i < cartes.length; i++) {
      for (var c = cartes[i].length - 1; c >= 0; c--) {
        if ((cartes[i][c] & carte).contains(point)) return (i, c);
      }
      if (cartes[i].isEmpty && place(i).contains(point)) return (i, null);
    }
    return null;
  }
}

class _EtatPlateau extends State<PlateauCartes> {
  /// Cartes emportées : pile et rang de la première.
  (int, int)? _prise;
  var _depart = Offset.zero;
  var _glisse = Offset.zero;

  // Les cartes déplacées en dernier passent devant, le temps de leur trajet.
  var _ou = <Carte, (int, int)>{};
  var _devant = <Carte>{};

  @override
  void didUpdateWidget(PlateauCartes ancien) {
    super.didUpdateWidget(ancien);
    if (ancien.version != widget.version) _prise = null;
  }

  void _suivre() {
    final ou = {
      for (var i = 0; i < widget.piles.length; i++)
        for (var c = 0; c < widget.piles[i].longueur; c++)
          widget.piles[i].cartes[c]: (i, c),
    };
    final changees = {
      for (final e in ou.entries)
        if (_ou[e.key] != e.value) e.key,
    };
    if (changees.isNotEmpty && _ou.isNotEmpty) _devant = changees;
    _ou = ou;
  }

  void _commencer(_Mesures m, Offset point) {
    final vise = m.sous(point);
    if (vise == null) return;
    final (pile, index) = vise;
    if (index == null || !widget.peutPrendre(pile, index)) return;
    setState(() {
      _prise = (pile, index);
      _depart = point;
      _glisse = Offset.zero;
      _devant = widget.piles[pile].cartes.sublist(index).toSet();
    });
  }

  void _lacher(_Mesures m) {
    final prise = _prise;
    if (prise == null) return;
    final (de, index) = prise;
    final tete = (m.cartes[de][index] + _glisse) & m.carte;
    // La pile la plus recouverte ; si elle refuse, les cartes reviennent.
    int? vers;
    var meilleure = 0.0;
    for (var i = 0; i < widget.piles.length; i++) {
      if (i == de) continue;
      final commun = m.zone(i).intersect(tete);
      if (commun.width <= 0 || commun.height <= 0) continue;
      final aire = commun.width * commun.height;
      if (aire > meilleure) {
        meilleure = aire;
        vers = i;
      }
    }
    setState(() => _prise = null);
    if (vers != null && widget.peutPoser(de, index, vers)) {
      widget.poser(de, index, vers);
    }
  }

  @override
  Widget build(BuildContext context) {
    _suivre();
    return LayoutBuilder(
      builder: (context, contraintes) {
        final m = _Mesures(contraintes.biggest, widget);
        final dessous = <Widget>[], dessus = <Widget>[];
        for (var i = 0; i < widget.piles.length; i++) {
          final pile = widget.piles[i];
          for (var c = 0; c < pile.longueur; c++) {
            final carte = pile.cartes[c];
            final emportee =
                _prise != null && _prise!.$1 == i && c >= _prise!.$2;
            final position =
                m.cartes[i][c] + (emportee ? _glisse : Offset.zero);
            final cachee = c < pile.cachees;
            (_devant.contains(carte) ? dessus : dessous).add(
              AnimatedPositioned(
                key: ValueKey('carte_${carte.id}'),
                duration: emportee ? Duration.zero : PlateauCartes.duree,
                left: position.dx,
                top: position.dy,
                width: m.largeur,
                height: m.hauteur,
                child: Semantics(
                  container: true,
                  label: cachee ? 'Carte cachée' : carte.nom,
                  child: CustomPaint(
                    painter: cachee
                        ? const PeintreDos()
                        : PeintreFace(
                            carte,
                            milieu:
                                widget.places[i].etalement !=
                                    Etalement.droite ||
                                c == pile.longueur - 1,
                          ),
                  ),
                ),
              ),
            );
          }
        }
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          dragStartBehavior: DragStartBehavior.down,
          onTapUp: (d) {
            final vise = m.sous(d.localPosition);
            if (vise != null) widget.appui(vise.$1, vise.$2);
          },
          onPanStart: (d) => _commencer(m, d.localPosition),
          onPanUpdate: (d) {
            if (_prise != null) {
              setState(() => _glisse = d.localPosition - _depart);
            }
          },
          onPanEnd: (_) => _lacher(m),
          onPanCancel: () => setState(() => _prise = null),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < widget.piles.length; i++)
                Positioned.fromRect(
                  key: ValueKey('place_$i'),
                  rect: m.place(i),
                  child: CustomPaint(
                    painter: PeintrePlace(widget.places[i].enseigne),
                  ),
                ),
              ...dessous,
              ...dessus,
            ],
          ),
        );
      },
    );
  }
}
