# PROJET_CONTEXTE — Pixelium

> Source de vérité absolue. Lire EN ENTIER avant toute action.
> Toute décision qui contredit ce fichier est interdite.
> Si une demande sort de ce cadre : poser UNE question avant d'agir.

**Famille** : Perso
**Dernière mise à jour** : 2026-12-30

---

## STATUT — fait foi pour les statuts (lu par Pilotage)

```
STATUT DU PROJET : Actif
MISSION : Mission 1, accueil, Solitaire et Démineur — En chantier
ÉTAPE : 10/10 — Clôture — S — En cours
REPRISE
  Fait : étapes 1 à 8 et clôture technique sur mission-1 ; banc vert (104 tests, outils\banc.py) ; vérification finale sans critère échoué ; APK à jour (build\app\outputs\flutter-apk\app-release.apk) ; étape 9 (easter egg) sortie, non tranchée.
  Reste : fusion sur accord écrit, essai de Kinder sur téléphone (dont sons réels et musique qui continue), validation écrite.
  Prochaine action : sur accord écrit de Kinder, fusionner mission-1 dans main et passer en « En attente de ton test » ; lui poser les points ouverts du CHANGELOG.
  Branche : mission-1, dépôt privé Kinder2149/Pixelium ; fusion sur accord écrit
  Date : 2026-12-30
SERVICES : section 2
IDÉES PARQUÉES :
  - V2 : Pinball 3D, Reversi, Mahjong, Échecs, SkiFree
```

---

## 1. IDENTITÉ

| Champ | Valeur |
|---|---|
| Nom | Pixelium |
| Famille | Perso |
| Type | Mobile (Android) |
| Profil de design | aucun : la compétence `conception` exclut les jeux ; la charte de la section 6 fait foi |
| Objectif (1 phrase) | Retrouver les jeux classiques de Windows sur Android, sans connexion, dans une seule app. |
| Statut | Voir le bloc STATUT en tête de fichier |
| Utilisateurs | Kinder d'abord, puis le public du Play Store une fois l'app validée |
| Dernière mise à jour | 2026-12-30 |

---

## 2. STACK ET SERVICES

**Socle** : 1 Mobile Flutter (Flutter, Dart). Aucune option retenue : ni compte, ni Firebase, ni connexion.

**Données** : sur le téléphone uniquement ; par `shared_preferences` (section 6).

**Services** : GitHub (dépôt privé Kinder2149/Pixelium ; outil : `git` et `gh`, connectés sur le PC fixe). Play Store à la mission 3.

---

## 4. FONCTIONNALITÉS

**✅ Stables**
- aucune (mission 1 pas encore essayée en entier par Kinder)

**🚧 En cours** (mission 1, codée et vérifiée, en attente de fusion et d'essai)
- Accueil, paramètres, statistiques, Solitaire, Démineur, bruitages

**❌ Bugs connus**
- aucun

**🔒 Hors scope** (ne jamais implémenter sans décision explicite)
- Pinball 3D, Reversi, Mahjong, Échecs, SkiFree (V2)
- Compte, connexion, classement en ligne
- Réglage de la force des adversaires à la Dame de Pique

---

## 5. RÈGLES DES JEUX

### Accueil et paramètres
- Ambiance gaming rétro ; un bloc arrondi par jeu, avec son logo et sa couleur ; pas de menu déroulant.
- Un clic sur un jeu ouvre le chargement, puis « Reprendre » ou « Nouvelle partie ».
- Un seul bandeau discret « D'autres jeux arrivent », sans liste des jeux.
- Paramètres : mode sombre ou clair, mentions légales, versions, easter egg (contenu à trancher par Kinder).

### Difficulté
Le niveau se choisit au moment de « Nouvelle partie ».

| Jeu | Niveaux |
|---|---|
| Démineur | Débutant, Intermédiaire, Expert ; grille Expert adaptée à l'écran du téléphone, en hauteur |
| Spider Solitaire | 1, 2 ou 4 couleurs |
| Solitaire | aucun ; réglage « tirer 1 ou 3 cartes » |
| FreeCell | aucun |
| Dame de Pique | un seul niveau d'adversaires |

### Scores

| Jeu | Affiché pendant la partie | Meilleur résultat gardé |
|---|---|---|
| Solitaire | Points, temps, coups | Plus haut score, séparé pour 1 ou 3 cartes |
| Démineur | Temps, mines restantes | Meilleur temps, par niveau |
| FreeCell | Temps, coups | Plus longue série de victoires |
| Spider Solitaire | Points, coups | Plus haut score, par niveau |
| Dame de Pique | Points des quatre joueurs | Plus petit total sur une partie gagnée |

Pour tous les jeux : parties jouées, parties gagnées, pourcentage de victoires.

### Règles communes de partie
- Une partie compte comme jouée dès le premier coup.
- « Nouvelle partie » alors qu'une autre est en cours compte comme une défaite, après un message d'avertissement.
- Quitter l'app ne perd rien : la partie attend dans « Reprendre » et le chronomètre s'arrête.

---

## 6. DÉCISIONS FIGÉES

> Prises et validées. Ne se remettent pas en question.

| Date | Décision | Raison |
|---|---|---|
| 2026-12-30 | Nom : Pixelium | Choix de Kinder. Recherche web : aucune app ni marque de ce nom exact ; registres officiels des marques non consultés |
| 2026-12-30 | Famille Perso, socle 1 Mobile Flutter | Usage personnel, puis publication ; socle existant |
| 2026-12-30 | App Android sans connexion ni compte, données sur le téléphone | Idée d'origine ; désinstaller l'app peut effacer les statistiques |
| 2026-12-30 | V1 de cinq jeux, en trois missions (section 9) | Une app installable à chaque mission ; style et gestes jugés tôt |
| 2026-12-30 | Accueil, bandeau, difficulté, scores et règles de partie : section 5 | Validés un par un, puis ensemble |
| 2026-12-30 | Style Windows redessiné, dessins et logos originaux, gestes des jeux mobiles actuels, bruitages libres de droits ; ni « Windows » ni « Microsoft » dans le nom | Éviter un problème de droits à la publication |
| 2026-12-30 | Charte, style de dessin : gros pixels pour toute l'app ; les écrans de jeu gardent ce style en se rapprochant de l'aspect et de la dynamique des jeux Windows d'origine (dessins toujours originaux, ligne précédente) | Choix de Kinder : respecter le côté rétro et retrouver la nostalgie des jeux |
| 2026-12-30 | Charte, fond : mode sombre et mode clair, réglables dans les paramètres ; au premier lancement, l'app prend le mode du téléphone ; le réglage change l'accueil, les paramètres et les statistiques, jamais les écrans de jeu, qui gardent leurs couleurs | Choix de Kinder ; garder la nostalgie des jeux d'origine |
| 2026-12-30 | Charte, accueil : la maquette `maquettes\accueil.html` fait foi pour le lettrage (titre et noms des jeux en gros pixels, autres textes nets), les logos, les couleurs (Solitaire vert, Démineur bleu, FreeCell orange, Spider violet, Dame de Pique framboise, identiques en sombre et en clair) et la disposition ; à la fin de la mission 1, seuls Solitaire et Démineur y figurent | Maquette validée par Kinder (« Je valide ») |
| 2026-12-30 | Plan de la mission 1 et tous ses critères : section 11 ; la maquette `maquettes\ecrans.html` fait foi pour le départ de partie, les paramètres, les statistiques, le Démineur et le Solitaire | Validés en une fois par Kinder (« Je valide ») |
| 2026-12-30 | Paquets autorisés : `shared_preferences` (données sur le téléphone) et `just_audio` (sons) ; tout autre attend l'accord de Kinder | Accord donné avec le plan ; déjà utilisés dans d'autres apps |
| 2026-12-30 | Dépôt git local et copie privée sur GitHub | Accord donné avec le plan ; le projet n'existait que sur un PC |

---

## 7. FICHIERS DE DOCUMENTATION

| Fichier | Note |
|---|---|
| PROJET_CONTEXTE.md | Ce fichier |
| CHANGELOG.md | Journal du projet |
| maquettes/ecrans.html | Maquette des autres écrans de la mission 1 (départ de partie, paramètres, statistiques, Démineur, Solitaire), validée le 2026-12-30 |
| outils/banc.py | Banc d'essai : analyse et tous les tests, résumé dans build/banc/resume.md |
| maquettes/accueil.html | Maquette de l'accueil, support de la charte, validée le 2026-12-30 |

---

## 8. SESSION EN COURS

**Graphify :** absent (à créer si Kinder le décide)
**Objectif de la session :** clôture de la mission 1 (2026-12-30)
**Résultat fin de session :** banc vert, vérification finale sans échec, branche envoyée ; fusion en attente

---

## 9. BACKLOG

1. Mission 1 : accueil, paramètres, statistiques, Solitaire et Démineur.
2. Mission 2 : FreeCell et Spider Solitaire (mêmes cartes et mêmes gestes que Solitaire).
3. Mission 3 : Dame de Pique (trois adversaires joués par le téléphone), contrôle du nom dans les registres de marques, puis publication (R74).

---

## 10. TESTS ET BANC D'ESSAI

Tests N1 à chaque étape (section 11). Banc : `outils/banc.py`, sans parcours sur émulateur. Rouges connus : aucun.

---

## 11. PLAN DE LA MISSION 1, validé par Kinder le 2026-12-30

> Preuve de chaque étape : N1 (R34). Les fichiers sont pressentis, le code n'existe pas encore.
> Rendu : chaque étape « design touché » suit les maquettes `maquettes\accueil.html` (étape 1) et `maquettes\ecrans.html` (étapes 2 à 7).
> Règles communes : sections 5 et 6 ; tout en français ; aucun paquet hors de la liste ci-dessous.

1. **Accueil.** Niveau S, design touché.
   Critère : l'app s'ouvre sur l'accueil de la maquette, avec Solitaire et Démineur ; elle prend le mode sombre ou clair du téléphone ; aucun texte ne déborde sur un petit écran.
   Périmètre : création du projet Flutter, `lib/main.dart`, `lib/ui/theme.dart`, `lib/ui/pixels.dart` (dessins et lettrage), `lib/ui/ecran_accueil.dart`, icône de l'app, tests.
2. **Paramètres.** Niveau S, design touché.
   Critère : depuis l'accueil, j'ouvre les paramètres ; je choisis sombre, clair ou « comme le téléphone », l'accueil change tout de suite et le choix reste après fermeture de l'app ; je lis les mentions légales et la version.
   Périmètre : `lib/ui/ecran_parametres.dart`, `lib/donnees/depot_reglages.dart`, `theme.dart`, `ecran_accueil.dart`, tests.
3. **Démineur jouable.** Niveau S, design touché.
   Critère : je choisis Débutant (9 × 9, 10 mines), Intermédiaire (16 × 16, 40 mines) ou Expert (16 de large × 30 de haut, 99 mines) ; un appui ouvre une case, un appui long pose un drapeau ; la première case n'est jamais une mine ; deux doigts agrandissent la grille ; le temps et les mines restantes s'affichent ; la partie se gagne et se perd correctement.
   Périmètre : `lib/jeux/demineur/` (règles, écran), `ecran_accueil.dart`, tests.
4. **Départ de partie et reprise.** Niveau S, design touché.
   Critère : un clic sur un jeu montre le chargement, puis « Reprendre » (seulement si une partie attend) ou « Nouvelle partie » ; je ferme l'app en pleine partie de Démineur, je la rouvre, « Reprendre » rend la même grille et le chronomètre n'a pas avancé ; « Nouvelle partie » avec une partie en cours m'avertit avant de compter une défaite.
   Périmètre : `lib/ui/ecran_depart.dart`, `lib/donnees/depot_parties.dart`, `jeux/demineur/`, tests.
5. **Statistiques.** Niveau S, design touché.
   Critère : l'écran montre pour chaque jeu les parties jouées, gagnées et le pourcentage, et pour le Démineur le meilleur temps par niveau ; une partie compte dès le premier coup ; les chiffres restent après fermeture de l'app.
   Périmètre : `lib/ui/ecran_statistiques.dart`, `lib/donnees/depot_statistiques.dart`, `ecran_accueil.dart`, `jeux/demineur/`, tests.
6. **Solitaire jouable.** Niveau S, design touché.
   Critère : je tire 1 ou 3 cartes selon le réglage ; je déplace une carte ou une suite en la faisant glisser, ou d'un appui vers une place possible ; un coup interdit ramène la carte à sa place ; je peux annuler mes coups ; la partie est gagnée quand les quatre couleurs sont montées ; les cartes se lisent bien sur un petit écran.
   Périmètre : `lib/jeux/cartes/` (réutilisé en mission 2), `lib/jeux/solitaire/`, `ecran_accueil.dart`, tests.
7. **Solitaire : points, reprise, statistiques, victoire.** Niveau S, design touché.
   Critère : points, temps et coups s'affichent (+10 carte montée, +5 carte posée depuis la pioche, +5 carte retournée, −15 carte redescendue, jamais sous zéro) ; la partie se reprend comme au Démineur ; le meilleur score est gardé à part pour 1 et 3 cartes ; une victoire lance une animation de cartes en cascade.
   Périmètre : `jeux/solitaire/`, `depot_parties.dart`, `depot_statistiques.dart`, `ecran_statistiques.dart`, tests.
8. **Bruitages.** Niveau S.
   Critère : carte posée, case ouverte, mine, victoire ont chacun leur son ; un réglage les coupe et ce choix reste après fermeture ; l'origine libre de droits de chaque son est écrite dans les mentions légales.
   Périmètre : `assets/sons/`, `lib/donnees/sons.dart`, `ecran_parametres.dart`, écrans de jeu, tests.
9. **Easter egg.** Niveau S. **En attente de Kinder** : contenu non tranché. S'il ne l'est pas quand le chantier arrive ici, l'étape sort de la mission sans la bloquer.
10. **Clôture** (`3_CHANTIER.md` §5). Niveau S.

**Compte par niveau** : H 0, S 10, O 0. Pas d'Opus : aucune vraie donnée existante, ni compte, ni connexion.

**Point d'intervention de Kinder** : après l'étape 3, essai du Démineur sur le téléphone, pour juger tôt le style et les gestes.

**Critère de fin de mission** : sur mon téléphone, en mode avion, j'ouvre Pixelium, je joue une partie complète de Démineur et une de Solitaire, je ferme l'app en pleine partie et je la reprends où elle en était ; mes statistiques sont justes ; le mode sombre ou clair et le réglage des sons restent comme je les ai laissés.

**Accords donnés avec le plan**
- Deux paquets : `shared_preferences` (garder réglages, parties et statistiques sur le téléphone ; déjà utilisé dans Mots du Large) et `just_audio` (jouer les sons ; déjà utilisé dans PaperClip2).
- Un dépôt git local et sa copie privée sur GitHub, avant l'étape 1.
