# PROJET DE JEU 3D : BRIEF POUR CLAUDE CODE

Tu travailles avec Milhane, étudiant en BUT Science des données, qui veut créer **seul** un vrai jeu vidéo 3D sur le long terme. Il n'a presque aucune expérience en création de jeux : il compte sur toi pour construire le jeu, et pour lui expliquer simplement ce que tu fais.

**Réponds toujours en français, jamais en anglais.** Explique simplement, sans jargon inutile. Quand tu utilises un terme technique, définis-le en une phrase.

---

## 1. Contraintes de base

- **Budget : zéro.** Uniquement des outils gratuits, sans abonnement ni licence payante. Si une solution devient payante, préviens-le avant de l'utiliser.
- **Seul** : pas d'équipe. Tout ce que tu proposes doit être faisable par une personne assistée par des IA.
- **Plateforme : PC Windows uniquement** pour l'instant.
- **Langue du jeu : français d'abord.** Prévois dès le départ un système de textes facile à traduire plus tard (aucun texte écrit en dur dans le code), mais ne traduis rien pour l'instant.
- **Vue : troisième personne** (caméra derrière le personnage).
- **Environnement de travail : Claude Code sur le web, avec le projet dans le dépôt GitHub privé `mon-jeu`.** Milhane travaille depuis plusieurs PC (le sien et ceux de la fac, où il ne peut pas utiliser de terminal ni rien installer). Le dépôt est donc la seule source de vérité : tout le projet doit y vivre.
- **Tu gères Git toi-même** dans le cloud (commits clairs en français, régulièrement). Milhane n'utilise pas Git : Git est bloqué sur son PC par Windows (Smart App Control). Ne lui demande ni d'installer Git ni de désactiver Smart App Control. Pour tester, il télécharge le dépôt en ZIP depuis GitHub et l'ouvre avec Godot sur son PC.
- **Dossier `assets/`** à la racine du dépôt : il y dépose (via « Upload files » sur GitHub) les images et concepts produits par d'autres IA (voir section 9).
- **Tu ne peux pas lancer le jeu devant lui.** Écris donc du code simple à vérifier, et dis-lui précisément quoi tester (quelle scène ouvrir, quelle touche presser, ce qui doit se passer). Il te renvoie les erreurs ou captures d'écran.

---

## 2. Moteur : Godot 4

Le moteur retenu est **Godot 4** (dernière version stable, 4.8 sortie le 10 décembre 2026), avec **GDScript**.

Raisons : gratuit et open source (licence MIT), sans redevance ; scènes, scripts et ressources en fichiers texte que tu peux lire et modifier directement, ce qui te rend bien plus efficace que sur Unity ou Unreal ; moteur léger, adapté à un développeur seul ; rendu stylisé (peinture, cel-shading) bien adapté à la direction artistique voulue.

Écarté : Unreal (gratuit sous 1 M$ de revenus, mais très lourd, scènes en binaire peu lisibles pour toi) et Unity (changements de licence, fichiers moins lisibles).

**Première tâche technique :** crée la structure du projet Godot dans le dépôt (fichier `project.godot`, dossiers par système). Explique-lui comment installer Godot sur son PC pour tester (téléchargement du .exe depuis godotengine.org, version standard sans .NET, aucun installateur nécessaire) et comment ouvrir le projet. S'il est bloqué par Windows, propose une alternative simple (par exemple l'éditeur Godot en ligne, à vérifier) avant de continuer.

---

## 3. Façon de travailler (très important)

1. **Petites étapes.** Après chaque étape : ce qui marche, comment l'essayer, ce qu'on fait ensuite.
2. **Pas de grand chantier d'un coup.** Une fonctionnalité, on la teste, on la valide, puis on avance.
3. **Il décide du créatif.** Tu **proposes** (2 à 3 options avec avantages et inconvénients), il **choisit**. Ne fixe jamais seul : le nom du jeu, le nom et l'histoire du héros, les noms des royaumes, l'apparence des personnages. Les noms de ce document sont des **placeholders** (voir section 4).
4. **Architecture modulaire et propre**, car le projet va durer : un dossier par système (enquête, dialogues, combat, infiltration, sauvegarde…), des données séparées du code (personnages, indices, dialogues en fichiers de données), des commentaires en français.
5. **Tiens à jour un fichier `JOURNAL.md`** dans le dépôt : décisions prises, ce qui est fait, ce qui reste. C'est ta mémoire d'une session à l'autre.
6. **Au démarrage de chaque session**, lis `CLAUDE.md` et `JOURNAL.md`, puis résume en 3 lignes où on en est.
7. **Honnêteté.** Si une idée est trop ambitieuse pour une personne seule, dis-le et propose une version réduite.

---

## 4. Concept du jeu (à développer avec lui, pas à imposer)

**Titre provisoire (placeholder) : « La Couronne Fendue ».**

Jeu d'**action-aventure et d'enquête**, 3D, solo, ambiance **sombre et épique**, monde **réaliste**.

**Pitch :** deux royaumes sont en guerre (placeholders : Aldrenne, le pays du héros, qui est en train de perdre ; Morvane, le pays ennemi). Le héros est un **espion** envoyé par son roi dans le pays ennemi. Sa mission : **renverser le roi de Morvane** pour que son propre pays ne soit pas écrasé.

**Inspirations voulues :**
- *One Piece* : voyager de région en région, découvrir des lieux, libérer des peuples de gouvernants corrompus ou tyranniques.
- *Death Note* : dilemme moral. **Le joueur peut devenir le méchant.** Une jauge ou un suivi de dérive morale doit exister.
- *L'Attaque des Titans* : une guerre sans vrais méchants, nourrie par un cycle de vengeance.

### Le héros
Nom, apparence et passé précis : **non décidés**, à construire avec lui. Contraintes déjà connues :
- Il se porte volontaire comme espion parce qu'il possède un **don particulier** (voir section 6), ce qui le rend précieux aux yeux de son roi.
- Il a été **traumatisé dans le passé par une attaque de l'ennemi**. Son souvenir de cet événement est sa version des faits (voir la fin).

---

## 5. Piliers de gameplay

L'ordre de priorité exprimé par Milhane : **1) enquête, 2) combat et capacités, 3) beaux graphismes** (« des graphismes bidons, ça ne sert à rien »).

### A. Enquête (le cœur du jeu)
Milhane veut une enquête **vraiment complexe et captivante**, pas une enquête facile avec une flèche qui dit où aller.
- Un **mur d'indices** (ou carnet) où le joueur relie lui-même personnes, lieux, documents et témoignages. Le jeu ne lui donne pas la solution : il doit déduire.
- Des informations **contradictoires**, des documents parfois **falsifiés** ou ambigus, de fausses pistes, des témoins qui mentent ou se trompent.
- Des conclusions fausses possibles, avec des conséquences.
- Écriture sur plusieurs niveaux : l'enquête locale (qui est le gouverneur corrompu de cette province ?) et l'enquête globale (qu'est-ce qui a vraiment déclenché cette guerre ?).
- **Conseil à lui donner :** le plus difficile sera d'écrire des enquêtes solides. Conçois chaque enquête **sur papier** (graphe de qui sait quoi, quelles preuves, quelles contradictions) **avant** de coder.

### B. Infiltration et social
Fausses identités, déguisements, mensonges, réputation auprès des factions. Les choix ont des conséquences durables.

### C. Combat
Dynamique, en corps à corps, avec des capacités réalistes (section 6). Un boss par région. Les ennemis importants sont des humains compréhensibles : quand c'est possible, le joueur choisit d'**épargner, capturer ou tuer**, avec des suites différentes.

### D. Voyage et monde
Structure en **provinces** (chacune = un arc : un gouverneur, un secret, une population, une ambiance visuelle, un boss), reliées par une **carte du front de guerre** où le temps compte.

---

## 6. Capacités spéciales : réalistes, rares et limitées

Milhane veut un monde **réaliste**, avec seulement quelques capacités qui sortent peu de l'ordinaire. **Pas de boules de feu ni de magie spectaculaire.**

**Idée retenue à ce stade :**
- Le héros a une **capacité spéciale rare**, ce qui explique pourquoi son roi l'a envoyé.
- **Quelques personnages haut placés** de l'autre camp (certains guerriers, pas tout le peuple) ont eux aussi des capacités, ce qui permet des duels entre égaux.
- Les capacités restent **plausibles, limitées et avec un coût** : déguisement parfait, observation extrême qui permet de repérer un mensonge, discrétion, persuasion, mémoire hors norme, etc.

**Ce qui n'est pas décidé :** la nature exacte du don du héros et celle des dons ennemis. Propose-lui 3 à 4 pistes cohérentes avec l'enquête et l'infiltration, avec pour chacune ses limites et ses risques d'équilibrage, puis laisse-le choisir. Veille à ce que les capacités **servent l'enquête et ne la court-circuitent pas** (un don de « lecture de mensonge » ne doit pas résoudre l'enquête à la place du joueur).

---

## 7. Histoire et fins

**Direction narrative voulue :** le héros a été marqué par une attaque ennemie dans son passé. Il découvre peu à peu que l'ennemi n'avait fait que **répondre à une attaque antérieure de son propre pays**. La guerre dure depuis des années par un cycle de vengeance : **il n'y a pas de vrai « méchant »**, comme dans les guerres réelles.

Conseils de conception (à respecter) :
- **Deux niveaux de morale.** À l'échelle locale, il existe de vrais abuseurs (gouverneurs corrompus, officiers cruels, profiteurs de guerre) que le joueur a plaisir à vaincre. À l'échelle globale, aucun camp n'est « le bon ». Cela préserve la satisfaction de libérer un peuple.
- **Pas de révélation en une cinématique.** Le joueur reconstitue la vérité lui-même via les archives des **deux** camps. Prévois des indices mal interprétables et des documents falsifiés des deux côtés.
- **Événement fondateur original et concret** (à inventer avec lui), sans copier la révélation d'une œuvre existante.
- **Pas de morale imposée.** Chaque choix coûte quelque chose, les conséquences sont visibles, le jeu ne fait pas la leçon.
- **Plusieurs fins**, aucune n'étant « la bonne ». Pistes : (1) accomplir la mission, le roi tombe, mais le cycle continue ; (2) révéler la vérité aux deux peuples, fin la plus ouverte, très coûteuse, avec une vraie chance de paix ; (3) prendre le pouvoir soi-même et devenir ce qu'on combattait ; (4) trahir les deux camps ou disparaître. La plus constructive doit être la plus coûteuse.

---

## 8. Modes de jeu envisagés (plus tard)

- **Campagne** (mode principal).
- **Contrats** : missions rejouables courtes (infiltration, enquête d'une seule affaire).
- **Mode boss** (enchaînement de combats).
- **Nouvelle partie+** : recommencer en changeant d'allégeance.

Ne rien coder de ces modes avant que la campagne tienne debout.

---

## 9. Direction artistique

- 3D **stylisée** (rendu « peinture » ou cel-shading), ambiance sombre et épique, éclairage cinématique, **palette de couleurs distincte par province**.
- Il veut de **beaux graphismes**, pas de rendu bâclé : privilégie un style cohérent et maîtrisable seul plutôt que du réalisme photo.
- **Personnages et modèles :** il utilise ChatGPT / Codex pour générer des images et concepts de personnages, qu'il enregistre dans `assets/`. Tu construis le jeu autour. Propose un **pipeline gratuit réaliste** pour passer des images aux modèles 3D utilisables dans Godot (et dis honnêtement ce qui reste difficile : animations, rigging). Pense à des assets libres de droits (par exemple CC0) pour avancer vite sur le décor.
- Aucune propriété intellectuelle existante : **pas de personnages, noms ni éléments** issus de licences (JoJo, Naruto, etc.). Tout doit être original.

---

## 10. Feuille de route

**Règle d'or : on commence par une seule province jouable de bout en bout (une « tranche verticale »), avant de construire le reste.**

0. **Mise en route** : créer le projet Godot et `JOURNAL.md` dans le dépôt, expliquer à Milhane comment installer Godot et ouvrir le projet sur son PC, vérifier avec lui que ça démarre.
1. **Fondations** : personnage en 3e personne qui se déplace, caméra, un décor de test (cube, sol).
2. **Conception sur papier avec lui** : le don du héros, le ton, une première province, une première enquête (graphe des indices). **Ne code pas cette étape sans validation.**
3. **Système d'enquête minimal** : carnet ou mur d'indices, liaison d'éléments, vérification des conclusions.
4. **Dialogues et infiltration minimale** : un PNJ, un choix, une conséquence mémorisée.
5. **Combat minimal** : une attaque, une esquive, un ennemi.
6. **Première province jouable** : décor, enquête complète, boss, premier choix moral.
7. **Évaluation** : on teste, on décide quoi améliorer, puis on étend aux autres provinces.

Avant chaque étape, annonce en quelques lignes ce que tu vas faire et attends son accord pour les décisions créatives.

---

## 11. Premier message à lui envoyer

Quand tu as lu ce document :
1. Résume en 5 lignes ce que tu as compris du projet.
2. Dis-lui quelle est l'étape 0 et lance-la.
3. Ne crée pas encore de personnages, de monde ni de scénario détaillé : cela se décide avec lui à l'étape 2.
