/// Écran de jeu : ses couleurs ne suivent pas le mode sombre ou clair.
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../donnees/depot_parties.dart';
import '../../donnees/depot_statistiques.dart';
import '../../donnees/sons.dart';
import '../../ui/theme.dart';
import '../../ui/pixels.dart';
import '../cartes/dessin_cartes.dart';
import '../cartes/plateau.dart';
import '../cartes/cartes.dart';
import 'cascade.dart';
import 'regles.dart';

const _blanc = Color(0xFFFFFFFF);
const _jaune = Color(0xFFFFD23F);

/// « 03:27 ».
String temps(Duration d) {
  String deux(int n) => n.toString().padLeft(2, '0');
  return '${deux(d.inSeconds ~/ 60)}:${deux(d.inSeconds % 60)}';
}

class EcranSolitaire extends StatefulWidget {
  const EcranSolitaire(
    this.tirage, {
    super.key,
    this.reprise,
    this.duree = Duration.zero,
    this.numero,
  });

  /// Nom sous lequel la partie est gardée.
  static const jeu = 'solitaire';

  final int tirage;

  /// Partie à continuer, et son temps de jeu.
  final PartieSolitaire? reprise;
  final Duration duree;

  /// Numéro de la partie gardée ; null pour une partie neuve.
  final int? numero;

  @override
  State<EcranSolitaire> createState() => _EtatEcran();
}

class _EtatEcran extends State<EcranSolitaire> with WidgetsBindingObserver {
  static const _pas = Duration(milliseconds: 100);
  static const _depot = DepotParties();

  late PartieSolitaire _partie =
      widget.reprise ?? PartieSolitaire(widget.tirage);
  late var _duree = widget.duree;
  late var _numero = widget.numero ?? _nouveauNumero();
  // Commencée dès le premier coup, même annulé ensuite.
  late var _commencee = widget.numero != null || _partie.coups > 0;
  var _cascadeFinie = false;
  var _quitte = false;
  var _auPremierPlan = true;
  Timer? _chrono;
  var _version = 0;

  static int _nouveauNumero() => DateTime.now().microsecondsSinceEpoch;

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
    if (!_auPremierPlan && !_partie.gagnee) _garder();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _chrono?.cancel();
    super.dispose();
  }

  /// Le chronomètre tourne pendant une partie commencée, au premier plan.
  void _reglerChrono() {
    if (_commencee && !_partie.gagnee && _auPremierPlan && !_quitte) {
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

  /// Garde la partie commencée ; gagnée, elle est comptée puis effacée.
  /// L'app peut être tuée à tout moment : appelé à chaque coup.
  void _garder() {
    if (!_commencee) return;
    const statistiques = DepotStatistiques();
    final niveau = '${_partie.tirage}';
    if (!_partie.gagnee) {
      statistiques.commencer(EcranSolitaire.jeu, _numero);
      _depot.enregistrer(EcranSolitaire.jeu, {
        ..._partie.enDonnees(),
        'niveau': niveau,
        'duree': _duree.inMilliseconds,
        'id': _numero,
      });
    } else {
      // Comptée avant d'être effacée : le numéro évite de la recompter.
      statistiques
          .terminer(
            EcranSolitaire.jeu,
            _numero,
            gagnee: true,
            niveau: niveau,
            score: _partie.points,
          )
          .then((_) => _depot.effacer(EcranSolitaire.jeu));
    }
  }

  void _jouer(bool Function() coup) {
    if (_partie.gagnee || !coup()) return;
    jouerSon(context, _partie.gagnee ? Son.victoire : Son.carte);
    _commencee = true;
    _version++;
    _reglerChrono();
    _garder();
    setState(() {});
  }

  void _appui(int pile, int? index) {
    if (_partie.gagnee) return;
    if (pile == PartieSolitaire.pioche) return _jouer(_partie.tirer);
    if (index == null || !_partie.peutPrendre(pile, index)) return;
    final vers = _partie.destination(pile, index);
    if (vers != null) _jouer(() => _partie.poser(pile, index, vers));
  }

  /// Nouvelle partie après une victoire, avec le réglage du moment.
  void _recommencer() => setState(() {
    _partie = PartieSolitaire(Reglages.de(context).cartesTirees);
    _duree = Duration.zero;
    _numero = _nouveauNumero();
    _commencee = false;
    _cascadeFinie = false;
    _version++;
    _reglerChrono();
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // En quittant l'écran : le temps écoulé depuis le dernier coup est gardé.
      onPopInvokedWithResult: (parti, _) {
        if (!parti) return;
        _quitte = true;
        _reglerChrono();
        // Gagnée, elle est déjà comptée.
        if (!_partie.gagnee) _garder();
      },
      child: _ecran(),
    );
  }

  Widget _ecran() {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: const Color(0x00000000),
        systemNavigationBarColor: couleurTapis,
      ),
      child: ColoredBox(
        color: couleurTapis,
        child: DefaultTextStyle(
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: _blanc,
            fontSize: 15,
          ),
          child: SafeArea(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(5, 14, 5, 8),
                  child: Column(
                    children: [
                      _barre(),
                      const SizedBox(height: 12),
                      Expanded(child: _plateau()),
                      const SizedBox(height: 8),
                      _Bouton(
                        'Annuler',
                        icone: Dessins.annuler,
                        action: () => _jouer(_partie.annuler),
                      ),
                    ],
                  ),
                ),
                if (_partie.gagnee)
                  _cascadeFinie
                      ? _victoire()
                      : Positioned.fill(
                          child: Cascade(
                            fin: () => setState(() => _cascadeFinie = true),
                          ),
                        ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _barre() {
    Widget compteur(String nom, String valeur, [Color couleur = _blanc]) =>
        Flexible(
          child: MergeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(nom, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 2),
                TextePixel(
                  valeur,
                  pixel: 2,
                  couleur: couleur,
                  ombre: const Color(0x00000000),
                ),
              ],
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          compteur('Points', '${_partie.points}', _jaune),
          compteur('Temps', temps(_duree)),
          compteur('Coups', '${_partie.coups}'),
        ],
      ),
    );
  }

  Widget _plateau() => SizedBox.expand(
    child: PlateauCartes(
      colonnes: 7,
      piles: _partie.piles,
      places: [
        const Place(0, 0),
        Place(1, 0, etalement: Etalement.droite, montrees: _partie.tirage),
        for (final e in Enseigne.values) Place(3 + e.index, 0, enseigne: e),
        for (var c = 0; c < 7; c++) Place(c, 1, etalement: Etalement.bas),
      ],
      version: _version,
      peutPrendre: (pile, index) =>
          !_partie.gagnee && _partie.peutPrendre(pile, index),
      peutPoser: _partie.peutPoser,
      poser: (de, index, vers) => _jouer(() => _partie.poser(de, index, vers)),
      appui: _appui,
    ),
  );

  Widget _victoire() => Positioned.fill(
    child: ColoredBox(
      color: const Color(0xB3000000),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ColoredBox(
            color: couleurBordCreux,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Partie gagnée !',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _jaune,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Bouton('Nouvelle partie', action: _recommencer),
                  const SizedBox(height: 8),
                  _Bouton(
                    'Quitter',
                    action: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Bouton extends StatelessWidget {
  const _Bouton(this.texte, {required this.action, this.icone});

  final String texte;
  final VoidCallback action;
  final List<String>? icone;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: action,
        child: ColoredBox(
          color: couleurCreux,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icone != null) ...[
                  ExcludeSemantics(
                    child: DessinPixel(
                      icone!,
                      pixel: 3,
                      couleur: _blanc,
                      nom: texte,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Flexible(child: Text(texte)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
