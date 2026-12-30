# Archive — Mission 1 (close le 2026-12-30)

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
