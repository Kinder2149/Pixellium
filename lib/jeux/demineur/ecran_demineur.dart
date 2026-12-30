/// Écran de jeu : ses couleurs ne suivent pas le mode sombre ou clair.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../donnees/depot_parties.dart';
import '../../donnees/depot_statistiques.dart';
import '../../donnees/sons.dart';
import '../../ui/ecran_depart.dart';
import '../../ui/pixels.dart';
import '../../ui/theme.dart';
import 'regles.dart';

const _gris = Color(0xFFC4C6CE);
const _grisBarre = Color(0xFFB2B5BF);
const _grisOuvert = Color(0xFFD3D5DC);
const _grisTrait = Color(0xFFA3A7B2);
const _grisOmbre = Color(0xFF80848F);
const _blanc = Color(0xFFFFFFFF);
const _noir = Color(0xFF1B1726);
const _rouge = Color(0xFFD8343F);
const _rougeCompteur = Color(0xFFFF5A4D);

const _chiffres = [
  Color(0xFF2B4FD0),
  Color(0xFF1F7A45),
  _rouge,
  Color(0xFF4B2A8C),
  Color(0xFF8A2F1C),
  Color(0xFF12747A),
  _noir,
  Color(0xFF6D7488),
];

class EcranDemineur extends StatefulWidget {
  const EcranDemineur(
    this.niveau, {
    super.key,
    this.reprise,
    this.duree = Duration.zero,
    this.numero,
  });

  /// Nom sous lequel la partie est gardée.
  static const jeu = 'demineur';

  final Niveau niveau;

  /// Partie en attente à reprendre, et son temps de jeu.
  final PartieDemineur? reprise;
  final Duration duree;

  /// Numéro de la partie reprise ; null pour une partie neuve.
  final int? numero;

  @override
  State<EcranDemineur> createState() => _EtatEcran();
}

class _EtatEcran extends State<EcranDemineur> with WidgetsBindingObserver {
  static const _pas = Duration(milliseconds: 100);

  static const _depot = DepotParties();

  late PartieDemineur _partie = widget.reprise ?? PartieDemineur(widget.niveau);
  late var _duree = widget.duree;
  late var _numero = widget.numero ?? _nouveauNumero();
  // Arrêt du chronomètre pendant l'avertissement et quand on quitte l'écran.
  var _enPause = false;
  Timer? _chrono;
  var _auPremierPlan = true;
  var _version = 0;

  final _vue = TransformationController();

  // Un appui ne compte que s'il s'est fait d'un seul doigt, sur une grille
  // immobile : un zoom ou un glissement n'ouvre jamais une case.
  var _doigts = 0;
  var _plusieursDoigts = false;
  Matrix4? _vueAuContact;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final etat = WidgetsBinding.instance.lifecycleState;
    _auPremierPlan = etat == null || etat == AppLifecycleState.resumed;
    _reglerChrono();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState etat) {
    _auPremierPlan = etat == AppLifecycleState.resumed;
    _reglerChrono();
    if (!_auPremierPlan) _garder();
  }

  static int _nouveauNumero() => DateTime.now().microsecondsSinceEpoch;

  /// Enregistre la partie commencée ; terminée, il n'y a plus rien à reprendre.
  /// Les statistiques sont comptées au passage : dès la première case ouverte
  /// (des drapeaux seuls ne sont ni gardés ni comptés), puis à la fin.
  /// L'app peut être tuée à tout moment : appelé à chaque coup.
  void _garder() {
    const statistiques = DepotStatistiques();
    if (_partie.etat == Etat.enCours) {
      statistiques.commencer(EcranDemineur.jeu, _numero);
      _depot.enregistrer(EcranDemineur.jeu, {
        ..._partie.enDonnees(),
        'duree': _duree.inMilliseconds,
        'id': _numero,
      });
    } else if (_partie.finie) {
      // Comptée avant d'être effacée : app tuée entre les deux, le numéro
      // empêche de la compter une seconde fois.
      statistiques
          .terminer(
            EcranDemineur.jeu,
            _numero,
            gagnee: _partie.etat == Etat.gagnee,
            niveau: widget.niveau.name,
            duree: _duree,
          )
          .then((_) => _depot.effacer(EcranDemineur.jeu));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _chrono?.cancel();
    _vue.dispose();
    super.dispose();
  }

  /// Le chronomètre tourne pendant une partie commencée, au premier plan.
  void _reglerChrono() {
    if (_partie.etat == Etat.enCours && _auPremierPlan && !_enPause) {
      _chrono ??= Timer.periodic(_pas, (_) {
        final avant = _duree.inSeconds;
        _duree += _pas;
        if (_duree.inSeconds != avant) setState(() {});
      });
    } else {
      _chrono?.cancel();
      _chrono = null;
    }
  }

  bool get _appuiFranc => !_plusieursDoigts && _vue.value == _vueAuContact;

  void _jouer(bool Function() coup) {
    if (!_appuiFranc) return;
    final ouvertes = _partie.ouvertes.length;
    if (!coup()) return;
    // Un drapeau n'ouvre rien : il reste muet.
    final son = switch (_partie.etat) {
      Etat.gagnee => Son.victoire,
      Etat.perdue => Son.mine,
      _ => _partie.ouvertes.length > ouvertes ? Son.caseOuverte : null,
    };
    if (son != null) jouerSon(context, son);
    _version++;
    _reglerChrono();
    _garder();
    setState(() {});
  }

  /// Le visage : en pleine partie, avertit avant de compter une défaite.
  Future<void> _visage() async {
    if (_enPause) return;
    if (_partie.etat == Etat.enCours) {
      _enPause = true;
      _reglerChrono();
      final oui = await confirmerAbandon(context, Palette.sombre);
      if (!mounted) return;
      _enPause = false;
      if (!oui) return _reglerChrono();
      await _depot.abandonner(EcranDemineur.jeu);
      if (!mounted) return;
    }
    _recommencer();
  }

  void _recommencer() {
    _partie = PartieDemineur(widget.niveau);
    _duree = Duration.zero;
    _numero = _nouveauNumero();
    _version++;
    _vue.value = Matrix4.identity();
    _reglerChrono();
    setState(() {});
  }

  static String _compteur(int n) => n < 0
      ? '-${min(-n, 99).toString().padLeft(2, '0')}'
      : min(n, 999).toString().padLeft(3, '0');

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // En quittant l'écran : le temps écoulé depuis le dernier coup est gardé.
      onPopInvokedWithResult: (parti, _) {
        if (!parti) return;
        _enPause = true;
        _reglerChrono();
        _garder();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: const Color(0x00000000),
          systemNavigationBarColor: _gris,
        ),
        child: ColoredBox(
          color: _gris,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _barre(),
                  const SizedBox(height: 10),
                  Expanded(child: _grille()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _barre() {
    final tete = switch (_partie.etat) {
      Etat.gagnee => Dessins.teteGagne,
      Etat.perdue => Dessins.tetePerdu,
      _ => Dessins.tete,
    };
    return CustomPaint(
      painter: const _Biseau(_grisBarre, 3, creux: true),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Afficheur('Mines restantes', _compteur(_partie.minesRestantes)),
            Semantics(
              button: true,
              label: 'Nouvelle partie',
              excludeSemantics: true,
              onTap: _visage,
              child: GestureDetector(
                onTap: _visage,
                child: CustomPaint(
                  painter: const _Biseau(_gris, 3),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: DessinPixel(tete, pixel: 3, nom: 'Visage'),
                  ),
                ),
              ),
            ),
            _Afficheur('Temps', _compteur(_duree.inSeconds)),
          ],
        ),
      ),
    );
  }

  Widget _grille() {
    return LayoutBuilder(
      builder: (context, place) {
        final niveau = widget.niveau;
        // La largeur tient toujours à l'écran ; la hauteur se fait glisser.
        final cote = min(
          40,
          (place.maxWidth / niveau.largeur).floor(),
        ).toDouble();
        final taille = Size(cote * niveau.largeur, cote * niveau.hauteur);

        int caseSous(Offset p) =>
            (p.dy ~/ cote).clamp(0, niveau.hauteur - 1) * niveau.largeur +
            (p.dx ~/ cote).clamp(0, niveau.largeur - 1);

        return Listener(
          onPointerDown: (_) {
            if (_doigts == 0) {
              _plusieursDoigts = false;
              _vueAuContact = _vue.value.clone();
            } else {
              _plusieursDoigts = true;
            }
            _doigts++;
          },
          onPointerUp: (_) => _doigts--,
          onPointerCancel: (_) => _doigts--,
          child: InteractiveViewer(
            transformationController: _vue,
            constrained: false,
            minScale: 1,
            maxScale: max(3, 64 / cote),
            child: SizedBox(
              width: max(place.maxWidth, taille.width),
              height: max(place.maxHeight, taille.height),
              child: Align(
                alignment: Alignment.topCenter,
                child: Semantics(
                  label: 'Grille ${niveau.nom}',
                  child: GestureDetector(
                    onTapUp: (d) =>
                        _jouer(() => _partie.ouvrir(caseSous(d.localPosition))),
                    onLongPressStart: (d) => _jouer(() {
                      final change = _partie.basculerDrapeau(
                        caseSous(d.localPosition),
                      );
                      if (change) HapticFeedback.mediumImpact();
                      return change;
                    }),
                    child: CustomPaint(
                      key: const Key('grille'),
                      size: taille,
                      painter: PeintreGrille(_partie, _version),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Compteur à chiffres rouges sur fond sombre.
class _Afficheur extends StatelessWidget {
  const _Afficheur(this.nom, this.valeur);

  final String nom, valeur;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: nom,
      child: ColoredBox(
        color: _noir,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
          child: TextePixel(
            valeur,
            pixel: 4,
            couleur: _rougeCompteur,
            ombre: const Color(0x00000000),
          ),
        ),
      ),
    );
  }
}

/// Fond à bord en relief (ou en creux).
class _Biseau extends CustomPainter {
  const _Biseau(this.fond, this.bord, {this.creux = false});

  final Color fond;
  final double bord;
  final bool creux;

  @override
  void paint(Canvas canvas, Size size) =>
      _biseau(canvas, Offset.zero & size, fond, bord, creux: creux);

  @override
  bool shouldRepaint(_Biseau ancien) => false;
}

void _biseau(
  Canvas canvas,
  Rect r,
  Color fond,
  double b, {
  bool creux = false,
}) {
  final hautGauche = Paint()..color = creux ? _grisOmbre : _blanc;
  final basDroite = Paint()..color = creux ? _blanc : _grisOmbre;
  canvas
    ..drawRect(r, Paint()..color = fond)
    ..drawRect(Rect.fromLTWH(r.left, r.top, r.width, b), hautGauche)
    ..drawRect(Rect.fromLTWH(r.left, r.top, b, r.height), hautGauche)
    ..drawRect(Rect.fromLTWH(r.left, r.bottom - b, r.width, b), basDroite)
    ..drawRect(Rect.fromLTWH(r.right - b, r.top, b, r.height), basDroite);
}

/// Toute la grille d'un seul dessin : 480 cases en Expert.
class PeintreGrille extends CustomPainter {
  PeintreGrille(this.partie, this.version);

  final PartieDemineur partie;
  final int version;

  @override
  void paint(Canvas canvas, Size size) {
    final largeur = partie.niveau.largeur;
    final cote = size.width / largeur;
    final p = max(1, (cote / 11).round()).toDouble();
    final bord = cote > 25 ? 4.0 : 2.0;
    final perdue = partie.etat == Etat.perdue;

    for (var i = 0; i < partie.niveau.cases; i++) {
      final r = Rect.fromLTWH(
        (i % largeur) * cote,
        (i ~/ largeur) * cote,
        cote,
        cote,
      );
      final mine = partie.mines.contains(i);
      final drapeau = partie.drapeaux.contains(i);
      final montree = perdue && mine && !drapeau;
      final fauxDrapeau = perdue && drapeau && !mine;

      void dessin(List<String> grille) => peindreDessin(
        canvas,
        grille,
        r.center - Offset(grille.first.length * p / 2, grille.length * p / 2),
        p,
      );

      if (partie.ouvertes.contains(i) || montree || fauxDrapeau) {
        canvas
          ..drawRect(
            r,
            Paint()..color = i == partie.explosee ? _rouge : _grisOuvert,
          )
          ..drawRect(
            Rect.fromLTWH(r.left, r.top, cote, 1),
            Paint()..color = _grisTrait,
          )
          ..drawRect(
            Rect.fromLTWH(r.left, r.top, 1, cote),
            Paint()..color = _grisTrait,
          );
        if (montree) {
          dessin(Dessins.mine);
        } else if (fauxDrapeau) {
          dessin(Dessins.mine);
          dessin(Dessins.croix);
        } else {
          final n = partie.autour(i);
          if (n > 0) {
            peindreLettre(
              canvas,
              '$n',
              r.center - Offset(2.5 * p, 3.5 * p),
              p,
              _chiffres[n - 1],
            );
          }
        }
      } else {
        _biseau(canvas, r, _gris, bord);
        if (drapeau) dessin(Dessins.drapeau);
      }
    }
  }

  @override
  bool shouldRepaint(PeintreGrille ancien) =>
      ancien.version != version || ancien.partie != partie;
}
