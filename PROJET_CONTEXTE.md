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
MISSION : Mission 1 bis, aides au jeu — Cadrage
REPRISE
  Fait : mission 1 close ; retour d'essai de Kinder transformé en plan (section 12).
  Reste : validation du plan par Kinder, puis chantier ; ensuite mission 2 (section 9).
  Prochaine action : obtenir « Je valide » sur la section 12, puis passer à « Plan prêt ».
  Branche : main (branche mission-1-bis à créer au chantier)
  Date : 2026-12-30
SERVICES : section 2
IDÉES PARQUÉES :
  - V2 : Pinball 3D, Reversi, Mahjong, Échecs, SkiFree
  - Solitaire : meilleur score limité aux parties gagnées ? (aujourd'hui les abandons comptent)
  - Cartes : lisibilité de la Dame (« D ») et du Valet (« V »)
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
- Accueil, paramètres, statistiques, Solitaire, Démineur, bruitages

**🚧 En cours**
- aucune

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
**Résultat fin de session :** mission 1 validée par Kinder et close

---

## 9. BACKLOG

2. Mission 2 : FreeCell et Spider Solitaire (mêmes cartes et mêmes gestes que Solitaire).
3. Mission 3 : Dame de Pique (trois adversaires joués par le téléphone), contrôle du nom dans les registres de marques, puis publication (R74) ; avant publication : version affichée et mentions légales (éditeur, contact).

---

## 10. TESTS ET BANC D'ESSAI

Tests N1 à chaque étape (section 11). Banc : `outils/banc.py`, sans parcours sur émulateur. Rouges connus : aucun.

---

## 11. PLAN DE LA MISSION 1, validé par Kinder le 2026-12-30

Mission close le 2026-12-30. Plan et critères : `archives/mission-1.md`.

---

## 12. PLAN DE LA MISSION 1 BIS (aides au jeu), à valider par Kinder

> Origine : essai de Kinder, deux parties de Solitaire bloquées. Preuve de chaque étape : N1. Aucun paquet en plus.

1. **Solitaire : cartes restantes, conseil, mélange.** Niveau S, design touché.
   Critère : le nombre de cartes restant dans la pioche est affiché ; « Conseil » met en évidence une carte à jouer et sa destination (ou la pioche), et dit quand il n'y a plus aucun coup utile ; « Mélanger » mélange les cartes de la pioche et de la défausse, sans toucher à la table, sans limite, sans changer les points, et s'annule comme un coup.
2. **Aide « ? » au Solitaire et au Démineur.** Niveau S, design touché.
   Critère : un « ? » sur chaque écran de jeu ouvre une explication courte (but, gestes, boutons) ; le chronomètre s'arrête pendant la lecture ; fermer rend la partie telle quelle.
3. **Clôture** (`3_CHANTIER.md` §5). Niveau S.

**Limite connue** : mélanger la pioche ne débloque pas toujours une partie ; en tirage 1 carte, toutes les cartes sont déjà accessibles, le mélange n'y change presque rien.

**Critère de fin** : sur mon téléphone, je vois le nombre de cartes de la pioche, j'obtiens un conseil, je mélange la pioche, et j'ouvre l'aide dans les deux jeux.
