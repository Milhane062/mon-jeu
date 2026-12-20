# Systèmes du jeu

Un dossier par système, pour que le projet reste rangé sur le long terme.
Chaque dossier contient ses scripts (`.gd`) et ses scènes (`.tscn`).

| Dossier        | Rôle |
|----------------|------|
| `joueur/`      | Déplacement du héros en 3e personne |
| `camera/`      | Caméra derrière le personnage |
| `enquete/`     | Carnet / mur d'indices, liaisons, conclusions |
| `dialogues/`   | Conversations avec les PNJ, choix |
| `infiltration/`| Déguisements, fausses identités, réputation |
| `combat/`      | Attaques, esquives, ennemis, boss |
| `sauvegarde/`  | Sauvegarde et chargement de la partie |
| `morale/`      | Suivi de la dérive morale du héros |
| `interface/`   | Menus, HUD (affichage à l'écran) |
| `monde/`       | Provinces, carte du front, temps qui passe |

Les **données** (personnages, indices, dialogues) ne vont pas ici mais dans
`donnees/`, séparées du code. Les **textes affichés** vont dans
`localisation/textes.csv`.
