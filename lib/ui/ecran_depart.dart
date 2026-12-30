import 'package:flutter/widgets.dart';

import '../donnees/depot_parties.dart';
import 'ecran_parametres.dart';
import 'pixels.dart';
import 'theme.dart';

/// Ce qu'un jeu dit de sa partie en attente, et l'écran qui la reprend.
typedef Reprise = ({String resume, WidgetBuilder ecran});

/// Une façon de commencer une partie (un niveau, par exemple).
typedef ChoixPartie = ({String nom, String detail, WidgetBuilder ecran});

/// Départ d'un jeu : chargement, puis « Reprendre » ou « Nouvelle partie ».
/// Écran de l'app, commun à tous les jeux : il suit le mode sombre ou clair.
class EcranDepart extends StatefulWidget {
  const EcranDepart({
    super.key,
    required this.jeu,
    required this.titre,
    required this.logo,
    required this.couleur,
    required this.choix,
    required this.reprise,
  });

  /// Nom sous lequel la partie est gardée.
  final String jeu;
  final String titre;
  final List<String> logo;
  final Color couleur;
  final List<ChoixPartie> choix;

  /// Rend null si la partie gardée ne peut pas être reprise.
  final Reprise? Function(Map<String, dynamic>) reprise;

  @override
  State<EcranDepart> createState() => _EtatDepart();
}

class _EtatDepart extends State<EcranDepart>
    with SingleTickerProviderStateMixin {
  static const _depot = DepotParties();

  late final _chargement = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  var _pret = false;
  var _occupe = false;
  Reprise? _attente;

  @override
  void initState() {
    super.initState();
    _ouvrir();
  }

  @override
  void dispose() {
    _chargement.dispose();
    super.dispose();
  }

  Future<void> _ouvrir() async {
    final lecture = _lire();
    await _chargement.forward();
    final attente = await lecture;
    if (!mounted) return;
    setState(() {
      _attente = attente;
      _pret = true;
    });
  }

  Future<Reprise?> _lire() async {
    final partie = await _depot.lire(widget.jeu);
    return partie == null ? null : widget.reprise(partie);
  }

  Future<void> _jouer(WidgetBuilder ecran) async {
    await Navigator.of(context)
        .push(PageRouteBuilder<void>(pageBuilder: (c, _, _) => ecran(c)));
    final attente = await _lire();
    if (mounted) setState(() => _attente = attente);
  }

  Future<void> _nouvelle(ChoixPartie choix) async {
    // Un double appui ne doit pas ouvrir deux parties.
    if (_occupe) return;
    _occupe = true;
    try {
      if (_attente != null) {
        if (!await confirmerAbandon(context, Palette.de(context))) return;
        await _depot.abandonner(widget.jeu);
        if (!mounted) return;
        setState(() => _attente = null);
      }
      _jouer(choix.ecran);
    } finally {
      _occupe = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.de(context);
    final attente = _attente;
    return FondPixelium(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Entete(widget.titre),
          const SizedBox(height: 16),
          Center(
            child: DessinPixel(
              // Le noir prend la couleur du jeu, lisible sur les deux fonds.
              [for (final l in widget.logo) l.replaceAll('K', 'C')],
              pixel: 8,
              couleur: widget.couleur,
              nom: widget.titre,
            ),
          ),
          const SizedBox(height: 34),
          if (!_pret) ...[
            const Text('Chargement…'),
            const SizedBox(height: 12),
            Center(child: _Barre(_chargement, widget.couleur, palette.bandeau)),
          ] else ...[
            if (attente != null) ...[
              Semantics(
                button: true,
                child: GestureDetector(
                  onTap: () => _jouer(attente.ecran),
                  child: BlocPixel(
                    couleur: widget.couleur,
                    hauteur: 92,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          height: 30,
                          child: TextePixel(
                            'REPRENDRE',
                            pixel: 3,
                            couleur: Color(0xFFFFFFFF),
                            ombre: Color(0x73000000),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          attente.resume,
                          style: const TextStyle(
                            color: Color(0xFFFFFFFF),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
            ],
            const Text('Nouvelle partie'),
            const SizedBox(height: 8),
            for (final choix in widget.choix) ...[
              Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _nouvelle(choix),
                  child: LigneBoite(choix.nom, choix.detail),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}

/// Barre de chargement en huit gros pixels.
class _Barre extends StatelessWidget {
  const _Barre(this.avance, this.couleur, this.vide);

  final Animation<double> avance;
  final Color couleur, vide;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: avance,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 8; i++)
            Padding(
              padding: const EdgeInsets.all(2),
              child: ColoredBox(
                color: i < avance.value * 8 ? couleur : vide,
                child: const SizedBox.square(dimension: 14),
              ),
            ),
        ],
      ),
    );
  }
}

/// Avertit avant d'abandonner la partie en cours ; vrai si l'on confirme.
/// Un écran de jeu donne une palette fixe : ses couleurs ne changent pas.
Future<bool> confirmerAbandon(BuildContext context, Palette palette) async {
  Widget bouton(BuildContext c, String texte, bool reponse, Color fond) =>
      Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(c).pop(reponse),
          child: ColoredBox(
            color: fond,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                texte,
                style: TextStyle(
                  color: reponse ? palette.fond : palette.texte,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      );

  final reponse = await showGeneralDialog<bool>(
    context: context,
    barrierColor: const Color(0xB3000000),
    pageBuilder: (c, _, _) => SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ColoredBox(
            color: palette.fond,
            child: DefaultTextStyle(
              style: TextStyle(
                fontFamily: 'Roboto',
                color: palette.texte,
                fontSize: 15,
              ),
              textAlign: TextAlign.center,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Une partie est en cours. En commencer une nouvelle '
                      'la comptera comme une défaite.',
                    ),
                    const SizedBox(height: 18),
                    bouton(c, 'Nouvelle partie', true, palette.titre),
                    const SizedBox(height: 8),
                    bouton(c, 'Annuler', false, palette.bandeau),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return reponse ?? false;
}
