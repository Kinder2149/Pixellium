/// Écran de jeu : ses couleurs ne suivent pas le mode sombre ou clair.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../ui/pixels.dart';
import '../cartes/dessin_cartes.dart';
import '../cartes/plateau.dart';
import '../cartes/cartes.dart';
import 'regles.dart';

const _blanc = Color(0xFFFFFFFF);
const _jaune = Color(0xFFFFD23F);

class EcranSolitaire extends StatefulWidget {
  const EcranSolitaire(this.tirage, {super.key, this.reprise});

  /// Nom sous lequel la partie sera gardée.
  static const jeu = 'solitaire';

  final int tirage;

  /// Partie à continuer.
  final PartieSolitaire? reprise;

  @override
  State<EcranSolitaire> createState() => _EtatEcran();
}

class _EtatEcran extends State<EcranSolitaire> {
  late PartieSolitaire _partie =
      widget.reprise ?? PartieSolitaire(widget.tirage);
  var _version = 0;

  void _jouer(bool Function() coup) {
    if (!coup()) return;
    setState(() => _version++);
  }

  void _appui(int pile, int? index) {
    if (_partie.gagnee) return;
    if (pile == PartieSolitaire.pioche) return _jouer(_partie.tirer);
    if (index == null || !_partie.peutPrendre(pile, index)) return;
    final vers = _partie.destination(pile, index);
    if (vers != null) _jouer(() => _partie.poser(pile, index, vers));
  }

  void _recommencer() => setState(() {
    _partie = PartieSolitaire(widget.tirage);
    _version++;
  });

  @override
  Widget build(BuildContext context) {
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
                if (_partie.gagnee) _victoire(),
              ],
            ),
          ),
        ),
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
