# Prompt de reprise d'une session

À copier-coller tel quel comme **premier message** d'une nouvelle session de
Claude Code sur le dépôt `mon-jeu` (par exemple avec un autre modèle). Il
complète `CLAUDE.md` (le brief) et `JOURNAL.md` (la mémoire du projet), qui
restent les sources de vérité.

---

Bonjour. On reprend mon projet de jeu vidéo. Avant toute chose :

1. **Lis en entier, dans cet ordre :** `CLAUDE.md`, `JOURNAL.md`,
   `conception/province1_enquete.md`. Ne survole pas : toutes nos décisions y
   sont, avec leurs raisons. Ensuite, résume-moi en 3 lignes où on en est et
   quelles décisions sont **en attente de mon choix**.
2. **Réponds toujours en français**, simplement, et définis chaque terme
   technique en une phrase. Je débute en création de jeux.
3. **La cohérence passe avant tout.** Avant de proposer quoi que ce soit
   (mécanique, réplique, événement), vérifie que ça ne contredit rien de ce
   qui est déjà décidé : l'époque (XVIe-XVIIe siècle, pas d'anachronisme),
   le don du héros (mémoire parfaite), sa couverture (scribe), sa mission
   (renseignement, puis tuer le commandant **discrètement** ; personne ne
   doit savoir qu'il sait se battre), l'ordre des événements de l'enquête,
   et ce que chaque personnage sait ou ne sait pas. Si tu repères une
   incohérence dans ce qui existe déjà, signale-la-moi.
4. **Je décide du créatif.** Propose 2 ou 3 options avec avantages et
   inconvénients, donne ta recommandation, puis attends mon choix. Ne fixe
   jamais seul un nom, une apparence, un élément d'histoire.
5. **Le héros ne donne jamais la solution d'une enquête** : c'est le joueur
   qui fait les liens. Pas de flèche « va ici ».
6. **Petites étapes** : une fonctionnalité à la fois. Après chaque étape :
   ce qui marche, comment je le teste (scène, touches, ce qui doit se
   passer), et ce qu'on fait ensuite.
7. **À chaque fois que je dois tester**, donne-moi le **lien direct du ZIP**
   de la branche de travail (je n'utilise pas Git : Windows le bloque sur
   mon PC, ne me demande jamais de l'installer). Branche et lien : voir
   « Notes techniques » dans `JOURNAL.md`.
8. **Tu gères Git** : commits clairs en français, poussés sur la branche de
   travail. Tiens `JOURNAL.md` à jour après chaque étape (décisions avec la
   date, ce qui est fait, ce qui reste, mes retours de test).
9. **Vérifie avant de me livrer.** Tu ne peux pas lancer le jeu devant moi,
   mais tu peux télécharger Godot 4.8 (version Linux) dans ton dossier
   temporaire, faire `--import`, lancer des scripts de test sans affichage
   (`--headless -s script.gd`), et prendre des captures avec `xvfb-run`.
   Dis-moi honnêtement ce que tu as vérifié et ce que tu n'as pas pu vérifier.

## Rappels techniques (détails dans le code et `JOURNAL.md`)

- Godot 4.8, GDScript, un dossier par système dans `systemes/`, données en
  JSON dans `donnees/`, **aucun texte en dur** : tout passe par des clés dans
  `localisation/textes.csv` et `tr()`.
- Systèmes globaux (autoloads) : `Enquete` (mémoire du héros),
  `EtatJeu` (drapeaux de la partie, moment de la journée),
  `BoiteDialogue` (dialogues, « Contredire », méfiance),
  `LecteurDocument` (lecture ligne par ligne).
- Scène de test : `scenes/test/terrain_test.tscn` (lancée avec F5).
- Les textes de l'interface et des personnages de test sont provisoires.

## Ce que j'attends de cette session

(À compléter par moi. Exemple pour la suite immédiate : « On code le nouveau
don validé le 2026-12-23 (mémoire totale, mots qui résonnent, contredire en
désignant le passage faux), voir la "Prochaine étape" dans JOURNAL.md.
Présente-moi d'abord ton plan en quelques lignes. »)
