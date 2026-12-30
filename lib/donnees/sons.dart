import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:just_audio/just_audio.dart';

import '../ui/theme.dart';

/// Les bruitages ; leurs fichiers sont créés par outils/creer_sons.py.
enum Son {
  carte('carte'),
  caseOuverte('case'),
  mine('mine'),
  victoire('victoire');

  const Son(this.fichier);

  final String fichier;

  String get asset => 'assets/sons/$fichier.wav';
}

/// Ce qui fait entendre un son ; remplacé dans les tests.
typedef Lecteur = void Function(Son son);

/// Fait entendre [son], sauf si les sons sont coupés. Ne fait jamais attendre
/// le jeu et ne lève jamais d'erreur.
void jouerSon(BuildContext context, Son son) {
  if (Reglages.de(context).sons) lecteurSons(son);
}

Lecteur lecteurSons = _JustAudio().jouer;

/// Un lecteur par son : un coup rapide relance le son au lieu de l'empiler.
class _JustAudio {
  final _lecteurs = <Son, Future<AudioPlayer>>{};

  Future<AudioPlayer> _charger(Son son) async {
    // Sans demande de priorité audio : la musique en cours continue.
    final lecteur = AudioPlayer(
      handleAudioSessionActivation: false,
      handleInterruptions: false,
      androidApplyAudioAttributes: false,
    );
    try {
      await lecteur.setAsset(son.asset);
      return lecteur;
    } catch (_) {
      unawaited(lecteur.dispose().catchError((_) {}));
      rethrow;
    }
  }

  void jouer(Son son) => unawaited(_jouer(son));

  Future<void> _jouer(Son son) async {
    try {
      final lecteur = await (_lecteurs[son] ??= _charger(son));
      await lecteur.seek(Duration.zero);
      // play() ne se termine qu'à la fin du son : pas d'attente.
      unawaited(lecteur.play().catchError((_) {}));
    } catch (_) {
      // Pas de son cette fois ; le chargement sera retenté.
      unawaited(
        _lecteurs.remove(son)?.then((l) => l.dispose()).catchError((_) {}),
      );
    }
  }
}
