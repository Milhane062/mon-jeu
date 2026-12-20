# JOURNAL DU PROJET

Mémoire du projet d'une session à l'autre : décisions, avancement, reste à faire.
Le plus récent en haut de chaque section.

---

## Où on en est

- **Étape 0 terminée et validée** (2026-12-20) : le projet s'ouvre et se lance sur le PC de Milhane.
- Prochaine étape : 1 (fondations : personnage en 3e personne, caméra, décor de test).

---

## Décisions prises

| Date       | Décision | Détail |
|------------|----------|--------|
| 2026-12-20 | **Style graphique : option C, semi-réaliste stylisé** | Choisi par Milhane. Proportions et matières crédibles, mais formes simplifiées, couleurs maîtrisées et éclairage travaillé (pas de photoréalisme). Palette distincte par province. |
| 2026-12-20 | Moteur : Godot 4.8 (version standard, GDScript) | Voir CLAUDE.md, section 2. |
| 2026-12-20 | Rendu : Forward+ | Le meilleur rendu de Godot pour la 3D (ombres, lumières). Si un PC de la fac est trop faible, Godot bascule automatiquement en mode compatibilité. |
| 2026-12-20 | Textes : système de traduction de Godot (`localisation/textes.csv`) | Aucun texte en dur dans le code : on utilise `tr("CLE")`. Seule la colonne `fr` existe pour l'instant. |
| 2026-12-20 | Résolution de base 1920×1080, fenêtre agrandie | Modifiable plus tard. |

Toujours **non décidés** (placeholders) : nom du jeu, nom/histoire/apparence du héros, noms des royaumes, don du héros.

---

## Fait

### 2026-12-20 : Étape 0 (mise en route)
- `CLAUDE.md` à la racine du dépôt (le brief du projet).
- Projet Godot créé : `project.godot`, icône, `.gitignore` (le cache `.godot/` n'est pas versionné).
- Arborescence :
  - `assets/` : images et concepts déposés par Milhane.
  - `scenes/` : scènes du jeu (pour l'instant `scenes/demarrage/`, un écran de test).
  - `systemes/` : un dossier par système (joueur, caméra, enquête, dialogues, infiltration, combat, sauvegarde, morale, interface, monde). Voir `systemes/LISEZMOI.md`.
  - `donnees/` : personnages, indices, dialogues (données séparées du code).
  - `localisation/` : textes du jeu.
- Écran de démarrage : affiche le titre provisoire, « Le projet démarre correctement. », la version de Godot ; Échap quitte.
- Vérifié dans le cloud avec Godot 4.8 (mode sans écran) : le projet s'importe et se lance sans erreur, les textes s'affichent bien depuis le CSV.

---

## Reste à faire

- [x] **Étape 0** : validée par Milhane le 2026-12-20 (Godot 4.8 installé, projet importé, écran de démarrage affiché avec F5).
- [ ] Étape 1 : fondations (personnage, caméra 3e personne, décor de test).
- [ ] Étape 2 : conception sur papier avec Milhane (don du héros, ton, première province, graphe de la première enquête). Ne pas coder sans validation.
- [ ] Plus tard : proposer le pipeline images IA vers modèles 3D, en cohérence avec le style C.

---

## Notes techniques

- Godot peut mettre un moment à afficher le contenu d'un dossier dans sa fenêtre « Importer » : attendre avant de conclure qu'il est vide.
- À l'ouverture, l'éditeur peut s'afficher sur l'onglet 3D même pour une scène 2D : c'est normal.

- Pour tester : télécharger le dépôt en ZIP sur GitHub (bouton vert « Code » > « Download ZIP », en choisissant la bonne branche), dézipper, puis dans Godot « Importer » > choisir `project.godot`.
- Branche de travail actuelle : `claude/friendly-noether-068w4n`.
