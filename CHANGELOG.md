# CHANGELOG — Pixelium

## 2026-12-30 — Création du projet
- Idée débroussaillée, challengée, puis décisions validées par Kinder (fiche, section 6).
- V1 de cinq jeux, livrée en trois missions.
- Charte, style de dessin : gros pixels, écrans de jeu proches de l'aspect et de la dynamique des jeux Windows (fiche, section 6).
- Charte, fond : modes sombre et clair, réglables dans les paramètres, mode du téléphone au premier lancement ; les écrans de jeu ne changent pas.
- Maquette de l'accueil créée (`maquettes/accueil.html`) et validée par Kinder : elle fait foi pour la charte de l'accueil.
- Profil de design : aucun (jeu). Plan de la mission 1 proposé (fiche, section 11).
- Maquette des autres écrans de la mission 1 créée (`maquettes/ecrans.html`).
- Plan de la mission 1, critères, maquettes, deux paquets et dépôt GitHub privé validés par Kinder : « Plan prêt ».
- Aucun code.

## 2026-12-30 — Mission 1, étape 1 : Accueil
- Projet Flutter créé (Android seul, `com.kinder2149.pixelium`, sans permission réseau dans la version livrée).
- Accueil de la maquette avec Solitaire et Démineur, sombre ou clair selon le téléphone ; dessins et lettrage en gros pixels, icône originale.
- Sans le paquet `material_ui` du modèle Flutter (non autorisé) : composants de base du SDK seuls.
- Preuve : analyse sans problème, 13 tests verts (petits écrans, texte agrandi), captures dans `build/captures`.

## 2026-12-30 — Mission 1, étape 2 : Paramètres
- Écran ouvert depuis l'accueil : apparence « Téléphone », sombre ou clair (appliquée tout de suite et gardée après fermeture ; mode du téléphone au premier lancement), mentions légales et version 0.1.0.
- Paquet `shared_preferences` ajouté (autorisé). « Sons » et « cartes tirées » de la maquette viendront avec les étapes 8 et 6 ; pas d'easter egg.
- Preuve : analyse sans problème, 25 tests verts (redémarrage simulé, petits écrans, texte agrandi), captures dans `build/captures`.

## 2026-12-30 — Mission 1, étape 3 : Démineur jouable
- Choix du niveau (Débutant, Intermédiaire, Expert) depuis l'accueil ; appui pour ouvrir, appui long pour le drapeau, première case toujours sûre, zoom à deux doigts, temps et mines restantes, victoire et défaite.
- Un zoom, un glissement ou un toucher sur une grille en mouvement n'ouvre jamais une case ; le chronomètre s'arrête quand l'app passe en arrière-plan.
- Le visage relance le même niveau. La partie n'est pas encore gardée quand on quitte l'écran (étape 4).
- Preuve : analyse sans problème, 49 tests verts (règles, gestes, petits écrans), captures dans `build/captures` conformes à la maquette.
- Notes pour la clôture : version affichée 0.1.0 (maquette : 1.0.0) ; mentions légales sans éditeur ni contact (à décider avant publication) ; Démineur : l'avertissement de « Nouvelle partie » par le visage est à faire à l'étape 4 ; barre des compteurs 8 px plus large que la grille en Débutant.

## 2026-12-30 — Mission 1, étape 4 : Départ de partie et reprise
- Un clic sur le Démineur montre le chargement, puis « Reprendre » (seulement si une partie attend) ou « Nouvelle partie » avec le niveau.
- La partie est gardée à chaque coup, au passage en arrière-plan et au retour ; reprise avec la même grille et le même temps ; partie finie : plus de « Reprendre ».
- « Nouvelle partie » ou le visage en pleine partie avertit avant d'abandonner ; l'abandon passe par un seul endroit, où l'étape 5 comptera la défaite.
- Écran de départ commun, réutilisable par le Solitaire. Une grille seulement marquée de drapeaux, sans case ouverte, n'est pas gardée.
- Preuve : analyse sans problème, 63 tests verts (fermeture et réouverture simulées, 320x568), captures `build/captures/depart_*`.

## 2026-12-30 — Mission 1, étape 5 : Statistiques
- Écran ouvert depuis l'accueil : par jeu, parties jouées, gagnées, pourcentage de victoires ; meilleur temps par niveau au Démineur ; Solitaire à zéro (scores aux étapes 6 et 7).
- Une partie compte dès la première case ouverte (des drapeaux seuls ne comptent pas) ; un abandon est une défaite ; reprise ou fin signalée deux fois : jamais comptée deux fois.
- Preuve : analyse sans problème, 74 tests verts (fermeture et réouverture simulées, 320x568), captures `build/captures/statistiques_*`.

## 2026-12-30 — Mission 1, étape 6 : Solitaire jouable
- Depuis l'accueil : écran de départ puis table de jeu ; tirage de 1 ou 3 cartes selon le nouveau réglage des paramètres (3 sans choix) ; glisser une carte ou une suite, ou un appui qui l'envoie (à monter d'abord) ; coup interdit : retour à sa place ; annulation sans limite ; message de victoire.
- Cartes, piles et gestes dans `lib/jeux/cartes/`, réutilisables en mission 2 ; dessins originaux.
- La partie n'est pas encore gardée quand on quitte l'écran ; points, temps, coups, reprise, statistiques et animation : étape 7.
- Preuve : analyse sans problème, 93 tests verts (règles, gestes, 320x568), captures `build/captures/solitaire_*`.

## 2026-12-30 — Mission 1, étape 7 : Solitaire, points, reprise, statistiques, victoire
- Points, temps et coups affichés (+10 carte montée, +5 posée depuis la pioche, +5 retournée, −15 redescendue, jamais sous zéro) ; l'annulation reprend les points.
- Partie gardée à chaque coup et reprise avec son réglage 1 ou 3 cartes ; chrono arrêté hors de l'écran ; abandon averti et compté en défaite.
- Meilleur score séparé pour 1 et 3 cartes (toute partie terminée, abandon compris) ; cascade de cartes à la victoire, abrégée d'un appui ; signe « : » ajouté au lettrage.
- Preuve : analyse sans problème, tests verts (barème, reprise simulée, scores, animation), captures `build/captures/solitaire_*`.
- Note pour la clôture, à demander à Kinder : le meilleur score du Solitaire compte aussi les parties abandonnées ; le limiter aux parties gagnées ?

## 2026-12-30 — Mission 1, étape 8 : Bruitages
- Carte posée (pioche et annulation comprises), case ouverte, mine et victoire ont chacun leur son ; réglage « Sons » (activés au départ) gardé après fermeture ; origine écrite dans les mentions légales.
- Sons créés pour Pixelium par `outils/creer_sons.py`. Paquet `just_audio` ajouté (autorisé), sans priorité audio demandée : la musique en cours ne doit pas être coupée (à vérifier à l'essai, avec les sons eux-mêmes).
- Autorisation « état du réseau » apportée par le lecteur de sons retirée de la version livrée.
- Preuve : analyse sans problème, 104 tests verts, captures dans `build/captures`, APK construit.
- Étape 9 (easter egg) sortie de la mission 1 : contenu non tranché (plan, section 11).

## 2026-12-30 — Mission 1, étape 10 : Clôture, avant vérification
- APK release à jour ; seule permission : celle, interne, qu'Android ajoute à toute app (aucun accès réseau).
- Banc créé (`outils/banc.py`, sans paquet ajouté) : analyse et tous les tests, résumé dans `build/banc/resume.md` ; verdict vert, 104 tests.
- Correction d'un test (pas de l'app) : « aucune permission » refusait aussi la ligne de l'étape 8 qui en retire une ; le banc l'a vu rouge au premier passage.
- Contrôle rapide sur émulateur (lecture seule, mode avion) : l'app se lance, l'accueil s'affiche, une partie de Solitaire s'ouvre.
- Fichiers hors périmètre : aucun. Prompt de vérification : `build/banc/PROMPT_VERIFICATION.md`.

### Points ouverts pour Kinder
- Le meilleur score du Solitaire compte aussi les parties abandonnées : le limiter aux parties gagnées ?
- Cartes : la Dame (« D ») ressemble à un 0 et le Valet (« V ») à un U en gros pixels ; à juger sur le téléphone.
- À essayer sur le téléphone : les sons, et la musique en cours qui doit continuer.
- Avant publication : version affichée 0.1.0 (maquette : 1.0.0) ; mentions légales sans éditeur ni contact.
- Démineur Débutant : barre des compteurs 8 px plus large que la grille (note de l'étape 3).
- Graphify absent du projet (carte du code non mise à jour, C6) : le créer avec `/graphify` ?
- Le banc n'a ni parcours sur émulateur (paquet `integration_test` à autoriser) ni mode démonstration avec données de test.

## 2026-12-30 — Mission 1 : vérification finale et résumé
- Vérification finale (session neuve) : aucun critère échoué. Sons réellement entendus, musique en cours et critère de fin sur téléphone réel : non vérifiés (essai de Kinder).
- Aucune partie jouée en entier de la donne à la victoire au Solitaire : les tests partent d'une partie presque gagnée.
- Remarques non bloquantes : mentions légales ne citant ni statistiques ni parties gardées ; contraste du texte sous « Reprendre » un peu faible (couleurs de la maquette) ; flèche de retour prise pour un haut-parleur sur les captures ; petites cases en Intermédiaire et Expert ; trèfle proche d'une croix.
- Résumé de la mission : accueil, paramètres, statistiques, Démineur et Solitaire jouables, parties reprises après fermeture, bruitages ; easter egg sorti. En attente de l'accord de fusion, puis de l'essai et de la validation écrite de Kinder.

## 2026-12-30 — Mission 1 : fusion
- Fusion de `mission-1` dans `main` sur accord écrit de Kinder ; mission « En attente de ton test ».

## 2026-12-30 — Mission 1 close
- Accueil, paramètres, statistiques, Solitaire, Démineur et bruitages : validation écrite de Kinder (« Je valide »). Détail : `archives/mission-1.md`.
