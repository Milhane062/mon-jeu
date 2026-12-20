# Textes du jeu

Aucun texte affiché au joueur n'est écrit en dur dans le code. Chaque texte a
une **clé** (ex. `DEMARRAGE_OK`) et sa valeur en français dans `textes.csv`.

Dans le code, on écrit `tr("DEMARRAGE_OK")` : Godot va chercher la phrase dans
la langue active. Pour traduire plus tard, il suffira d'ajouter une colonne
(`en`, `es`…) au fichier CSV.
