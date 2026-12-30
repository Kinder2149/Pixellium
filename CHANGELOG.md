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
