# JOURNAL DU PROJET

Mémoire du projet d'une session à l'autre : décisions, avancement, reste à faire.
Le plus récent en haut de chaque section.

---

## Où on en est

- Étape 0 terminée et validée (2026-12-20).
- **Étape 1 (fondations) validée** par Milhane (2026-12-20), avec un saut raccourci.
- **Étape 2 (conception sur papier) validée** (2026-12-20) : don, règle des dons, caractère, ton, époque, première province et enquête v2 (`conception/province1_enquete.md`). Points ouverts pour plus tard : boss, fausse identité, forme du tutoriel, choix facultatif du greffier.
- **Étape 3 testée par Milhane** : tout fonctionne. Retours : le carnet doit être plus esthétique (prévu) et **la mécanique de liaison est à revoir** (« c'est le jeu qui trouve les conclusions »). Les alternatives proposées (phrases à trous, questions ouvertes, mélange) ne l'enchantent pas : il trouve l'enquête « ennuyeuse, pas assez amusante ». Il consulte Gemini avec un prompt complet (`conception/prompt_gemini_enquete.md`) ; il renverra l'idée retenue pour avis. **Ne pas recoder la mécanique avant.**
- 2026-12-22 : Milhane a envoyé sa discussion avec Gemini. Direction proposée : **une enquête vécue dans le monde 3D** plutôt que dans un menu. Des **pistes** (questions claires qui servent d'objectifs) découpées en **petites missions**. On **observe et mémorise** des détails, on **écoute** les conversations à couvert, on fait un **« duel verbal »** où l'on présente le bon souvenir pour faire craquer un PNJ, et on se poste **au bon endroit, au bon moment** (embuscade, filature). Filets anti-blocage : les rumeurs payantes de l'aubergiste et une concentration mémorielle limitée. Gardé pour plus tard : la falsification de documents (pour les choix de fin de province) et l'« écho mémoriel » (scène figée, pour le tutoriel du don). En attente de la validation de Milhane sur la direction et l'ordre des étapes.
- 2026-12-22 : ce que Milhane aime le plus : **appuyer sur une touche pour enregistrer un souvenir**, aussi pendant une conversation (pour retenir une phrase). Il a demandé une explication simple du duel verbal.
- 2026-12-22 : **direction validée par Milhane** (« oui on fait ça »). Voix : **texte seul pendant le développement** ; on testera plus tard une synthèse vocale libre (Piper) sur quelques scènes clés, une fois la province 1 finie. **Prototype du duel verbal validé** (« vraiment pas mal, un vrai potentiel »).

- **2026-12-23 : où on en est.** Prototypes en place et testés par Milhane : mémoriser (F), duel verbal (Contredire, méfiance), lecture de documents ligne par ligne, écoute discrète en sous-titres, moments de la journée (T), infiltration (zone interdite, garde qui voit, entend, cherche ; excuses ; méfiance de la garnison). **Deux discussions, tranchées et validées par Milhane le 2026-12-23 :**
  1. **Le don et le nombre de souvenirs** : remarque de Milhane, un joueur mémoriserait tout (F partout), ce qui noie le duel verbal sous les choix ; et un héros à mémoire parfaite retient tout, il ne « choisit » pas ce qu'il retient : incohérence. 1re série d'options (A « souvenirs en tête » limités, B coût par mémorisation, C filtres) : **refusée**. Objection de Milhane à A : à quoi servent les autres souvenirs, et le joueur ne peut pas deviner à l'avance lequel sera utile. Il veut une solution qui unifie tout, et des variantes de B (un coût) cohérentes avec « il retient tout ». 2e série proposée le 2026-12-23 : **D, la mémoire totale fouillée par mot-clé** (tout est enregistré automatiquement ; face à un mensonge, le joueur désigne le passage qu'il croit faux, et la mémoire ne remonte que les 2 à 4 souvenirs liés, dont des leurres) ; coûts possibles : **B1 l'hésitation** (fouiller sa mémoire en pleine conversation se voit : la patience du personnage baisse), **B2 il ne peut pas oublier** (souvenirs traumatisants qui ressurgissent malgré lui, lien avec son passé), **B3 la surcharge** (lieux bondés : trop d'informations, l'écoute devient difficile). Recommandation : D + B1, B2 plus tard pour l'histoire. Objections de Milhane : (1) faut-il une indication quand un personnage ment ? (2) B1 n'a pas de sens avec D, puisque les souvenirs liés remontent tout seuls (juste : B1 abandonnée). **Proposition révisée** : D + **mots qui « résonnent »** (les mots d'une réplique liés à des souvenirs sont discrètement soulignés, dans les phrases vraies comme dans les mensonges : le don signale « tu sais quelque chose là-dessus », jamais « il ment ») ; le coût en dialogue reste la méfiance (mauvaise accusation) ; le vrai coût du don est **B2 (il ne peut pas oublier)**, pour l'histoire. **VALIDÉ le 2026-12-23.**
  2. **Le final de la province 1 : décidé le 2026-12-23, option 3.** Assassinat discret du commandant (méthode à choisir plus tard, cohérente avec l'époque). Le héros propose un plan à partir de ce que le joueur a découvert, si le joueur n'a pas commis de fautes ; si l'entourage se méfie, il bloque l'accès (l'éliminer ou le berner, par exemple avec un faux ordre écrit par le scribe). S'il est surpris : **combat à finir avant l'arrivée des témoins** ; si des témoins arrivent, il doit les tuer aussi (coût moral) ou fuir ; s'il perd, il recommence juste avant l'assassinat (point de reprise). Question de Milhane : si les témoins arrivent, on recommence ou on continue ? Proposition : **on continue** (pas de retour en arrière) : tuer les témoins (coût moral, renforts) ou fuir (couverture grillée, la province se termine autrement, la suite est plus dure) ; on ne recommence que si le héros meurt. Pour la province 1, seulement deux issues : « propre » ou « grillé ». **VALIDÉ le 2026-12-23.**
- 2026-12-23 : Milhane changera de session (autre modèle) **une fois les décisions sur le don et le final tranchées**.
- 2026-12-23 : Milhane veut pouvoir reprendre avec un autre modèle : prompt de reprise écrit dans `conception/prompt_reprise_session.md`.

---

## Décisions prises

| Date       | Décision | Détail |
|------------|----------|--------|
| 2026-12-20 | **Style graphique : option C, semi-réaliste stylisé** | Choisi par Milhane. Proportions et matières crédibles, mais formes simplifiées, couleurs maîtrisées et éclairage travaillé (pas de photoréalisme). Palette distincte par province. |
| 2026-12-20 | Moteur : Godot 4.8 (version standard, GDScript) | Voir CLAUDE.md, section 2. |
| 2026-12-20 | Rendu : Forward+ | Le meilleur rendu de Godot pour la 3D (ombres, lumières). Si un PC de la fac est trop faible, Godot bascule automatiquement en mode compatibilité. |
| 2026-12-20 | Textes : système de traduction de Godot (`localisation/textes.csv`) | Aucun texte en dur dans le code : on utilise `tr("CLE")`. Seule la colonne `fr` existe pour l'instant. |
| 2026-12-20 | **Don du héros : la mémoire parfaite** (piste A) | Il retient tout ce qu'il voit ou entend et peut « rejouer » un souvenir pour y chercher un détail. Il se souvient des faits mais ne les interprète pas (un faux document reste faux). Coût : il n'oublie rien, traumatismes et crimes compris, et ses souvenirs pèsent plus lourd quand la morale dérive. Idée en suspens : un talent appris (non magique) de déguisement, à rediscuter. |
| 2026-12-20 | **Les dons dans le monde : option 3, « il se croit le seul »** | Au départ, le héros et son roi le croient unique. En Morvane, il découvre que 2 ou 3 personnes au plus dans tout le jeu ont aussi un don, gardées pour les moments importants. Les boss de province sont des humains sans don. Piste ouverte : un ennemi doué dont le don s'oppose au sien (faire douter les gens de leurs souvenirs). |
| 2026-12-20 | **Caractère du héros : très intelligent et très fier** | Fier de son pays et de lui-même. Exemple de mission donné par Milhane : on lui ordonne de tuer un haut placé détestable (violeur, profiteur, ou simple haine) qui pourrait le mettre en danger. Nom, apparence et passé précis toujours non décidés. |
| 2026-12-20 | **Ton : sombre avec des respirations** (option 2) | Ambiance lourde, mais des moments calmes et humains (auberge, marché, complicité, humour sec venant de la fierté du héros). Idée de Milhane : en espion, il fait semblant d'aimer les gens… ou finit par s'attacher à certains. Ce qui choque passe par ce qu'on comprend plus que par ce qu'on montre. |
| 2026-12-20 | **Première province : la ville-garnison de la frontière** (option A) | Ville proche du front : soldats, réfugiés, profiteurs. Haut placé détestable : le commandant de la garnison, qui détourne les rations des soldats et des réfugiés. Secret : des réfugiés disparaissent (officiellement des « déserteurs »). Ambiance : pluie, boue, bois sombre, lanternes ; palette gris-bleu et brun. C'est aussi l'entrée du héros en Morvane et sa première fausse identité. Doit rester petite (une ville, une dizaine de PNJ, une enquête, un boss). |
| 2026-12-20 | Provinces suivantes possibles : la ville minière (B) et le port marchand (C) | Gardées pour plus tard, comme arcs avec leurs propres décors. Ville minière : gouverneur des mines, prisonniers d'Aldrenne, effondrement maquillé ; brume, roche, forges ; ocre/noir/orange. Port : marchand qui vend des armes aux deux camps, navire coulé ; brume salée, quais ; vert-de-gris/bleu nuit. |
| 2026-12-20 | **Première enquête, vérité cachée : l'enrôlement forcé** (option 2) | Les réfugiés valides sont enrôlés sous de faux noms et envoyés en première ligne pour remplacer des soldats morts ; sur le papier les effectifs sont complets et le commandant continue de toucher la solde des morts. Une deuxième couche est prévue : un complice sympathique (à définir). |
| 2026-12-20 | **Accroche de la première enquête : le meurtre du réfugié** (idée de Milhane) | Un réfugié accuse publiquement le commandant du trafic de rations ; le commandant l'abat froidement, sans se cacher (les corrompus ne se cachent pas). Le héros en est témoin : c'est la naissance de sa haine pour ce premier méchant. L'enquête ne porte donc pas sur « qui a tué » mais sur « où partent les réfugiés » et « comment le faire tomber ». |
| 2026-12-20 | **Le commandant : un officier parmi tant d'autres, sans don** | Pas très haut placé. Renforce l'idée d'un système : le faire tomber ne règle pas tout. |
| 2026-12-20 | **Époque : poudre récente et rare** (type XVIe-XVIIe siècle) | Épée = arme principale ; quelques pistolets et mousquets à un coup, réservés aux officiers et à l'élite. Cohérent avec les décisions précédentes (épée, registres et faux documents, guerre de provinces, port marchand, forges). Le commandant abat le réfugié au pistolet : le seul coup de feu de la ville, l'arme du pouvoir. |
| 2026-12-20 | Ajouts retenus pour l'accroche | (1) La scène du meurtre sert d'introduction / tutoriel à la mémoire parfaite (principe validé, forme à adapter). (2) Le réfugié tué est de Morvane : première fissure dans la fierté du héros. (3) Seulement la version officielle « légitime défense » ; **le but du héros est de tuer le commandant discrètement**, pas de convaincre l'opinion (ce qui le mettrait en danger). Gardé de côté, non exclu : le dilemme « frapper vite ou rester caché ». |
| 2026-12-20 | **Retours de Milhane sur l'enquête (v2)** | Mission officielle = **renseignement** ; le désir de tuer le commandant naît du meurtre. Le héros analyse avant d'agir. Le réfugié accuse le commandant de **détourner les rations**. L'enrôlement forcé est une **information stratégique** à transmettre à Aldrenne (garnison plus faible qu'annoncé = point d'attaque). Personnages gardés : commandant, victime, sœur, jeune soldat, greffier, aubergiste, sergent, inspecteur. Retirés : guérisseuse, marchand de grain. Enquête qui fait réfléchir sans être trop dure : pas de fausse piste ajoutée en province 1. |
| 2026-12-20 | **Écran d'enquête : option C (carnet + mur d'indices)** | Choix de Milhane, pour visualiser le rendu dès le test. Onglet « Notes » (liste, détail, bouton Relier) et onglet « Mur » (fiches épinglées, fils rouges, fiches déplaçables, liaison en cliquant sur deux fiches). Le jeu est en pause quand le carnet est ouvert. |
| 2026-12-22 | **Mécanique d'enquête : mémoriser (F) + duel verbal** | Le joueur fixe des souvenirs avec F : un détail du décor (rien n'est ramassé) ou une phrase pendant un dialogue. Dans un dialogue, sur un mensonge, l'option « Contredire » permet de citer un souvenir (le héros le dit à voix haute, mot pour mot). Bon souvenir : le personnage craque. Mauvais : sa méfiance monte ; au maximum (2), il se ferme pour de bon. Les déductions automatiques (liaison de deux fiches) sont supprimées ; le mur reste un simple tableau visuel. Le héros ne commente jamais la solution : c'est le joueur qui fait le lien. |
| 2026-12-22 | **Couverture du héros (province 1) : scribe** de l'administration militaire | Colle à la mémoire parfaite (registres, avis, comptes, documents falsifiés), à l'écoute (un employé invisible devant qui on parle) et à la future falsification. Son talent à l'épée reste **secret** : personne ne doit savoir qu'il sait se battre (sauf ses éventuels alliés), puisque sa mission est de tuer le commandant discrètement. Plus tard, il pourra changer de rôle selon les provinces ; ce sera facile à justifier. |
| 2026-12-22 | **Lecture des documents : option B** | Le document s'ouvre en grand (registre, lettre…), ligne par ligne. Le joueur survole une ligne et appuie sur F pour la mémoriser. Toutes les lignes sont mémorisables et présentées de la même façon : rien ne signale la ligne importante. Une ligne de document peut être citée dans un duel verbal. Documents courts (10-12 lignes max). |
| 2026-12-23 | **Le don, version définitive : la mémoire totale** | Le héros **retient tout automatiquement** (vu, entendu, lu), sans touche ; le carnet range tout par personne, lieu et sujet. En dialogue, les mots d'une réplique **liés à ses souvenirs sont discrètement soulignés** (« ils résonnent »), dans les phrases vraies comme dans les mensonges : le don dit « tu sais quelque chose là-dessus », jamais « il ment ». Pour contredire, le joueur **désigne le passage qu'il croit faux**, et seuls les 2 à 4 souvenirs liés remontent (dont des leurres) ; il choisit celui qui démonte le mensonge. Le coût en dialogue reste la **méfiance**. La touche F devient un simple **marque-page** (souvenir marqué important dans le carnet, jamais obligatoire). Le vrai coût du don : **il ne peut pas oublier** (scènes douloureuses qui reviennent malgré lui ; plus tard, avec l'histoire). Cohérence avec son passé : son souvenir de l'attaque est **exact mais incomplet** (il a vu une partie des faits, sans le contexte). Remplace la mémorisation volontaire avec F. |
| 2026-12-23 | **Touches : E = parler, F = mémoire** | Demande de Milhane : la touche pour parler et celle pour enregistrer un souvenir doivent être différentes. F sert à examiner un détail, lire un document et marquer un souvenir. Un détail du décor n'est retenu que si on l'examine (option 1A). |
| 2026-12-23 | **Fausses désertions : le faux engagement** (option 2A) | L'avis dit que le réfugié s'est engagé, a signé, puis a déserté. Le registre ne mentionne plus de recrues du camp. Détails dans `conception/province1_enquete.md`. |
| 2026-12-23 | **Le commandant meurt forcément** (option 3A) | Le choix porte sur la manière et sur ce qu'on dit au roi. Remplace « laisser vivre » et « chantage ». |
| 2026-12-23 | **Le final de la province 1** | Assassinat discret du commandant (méthode à choisir, cohérente avec l'époque). Le héros propose un plan à partir de ce que le joueur a découvert, si le joueur n'a pas commis de fautes. Entourage méfiant : il bloque l'accès (l'éliminer ou le berner, par exemple avec un faux ordre écrit par le scribe). Surpris : combat à finir avant l'arrivée des témoins. Témoins arrivés : **on continue** (les tuer, avec coût moral et renforts, ou fuir, couverture grillée). On ne recommence (juste avant l'assassinat) que si le héros meurt. Deux issues pour la province 1 : « propre » ou « grillé ». |
| 2026-12-23 | **Règle commune à tous les personnages : la fermeture** | Méfiance au maximum : le personnage t'envoie balader et **on ne peut plus jamais lui parler** (« Ne veut plus te parler », E ne fait rien). Version corrigée le 2026-12-23 à la demande de Milhane (d'abord, il y avait une dernière réplique au retour : supprimée). Et chaque personnage change de réplique quand on revient le voir après un événement (comme le garde) : cohérence voulue par Milhane. |
| 2026-12-22 | **Prévention : ordre des événements** | Remarque de Milhane : certains événements devront arriver avant d'autres (selon les rôles et les personnages), sans incohérence. À prévoir quand on construira la province 1 : conditions d'apparition (« ce dialogue, ce document, cette conversation n'existe qu'après tel drapeau »), en s'appuyant sur EtatJeu et les débuts conditionnels déjà en place. Pas urgent. |
| 2026-12-22 | Lien du ZIP | Milhane veut le lien de téléchargement à chaque demande de test. |
| 2026-12-22 | **Pris par un garde : option B, l'excuse du scribe** | Un dialogue s'ouvre, le joueur choisit une excuse ; la **méfiance de la garnison** monte (+1 excuse crédible, +2 excuse faible) et reste pour toute la partie. Au maximum (4), la couverture est grillée (conséquences à décider plus tard ; idée : les soupçons retombent sur le scribe à la mort du commandant). Option C (excuses fondées sur les souvenirs) gardée pour la province 1. L'infiltration sert à récolter des preuves, préparer des moments clés et, au final, abattre le commandant discrètement. |
| 2026-12-22 | Voix des personnages : texte seul pour l'instant | Gratuit et modifiable à volonté. Piper (synthèse vocale libre, à vérifier licence par voix) à tester plus tard sur quelques scènes. |
| 2026-12-20 | Combat : héros fort, piste de l'épée | Idée de Milhane, à détailler à l'étape 5 (combat), pas avant. |
| 2026-12-20 | Commandes en touches « physiques » | ZQSD sur AZERTY (= WASD sur QWERTY) + flèches, Maj pour courir, Espace pour sauter. Déclarées dans `project.godot` (Projet > Paramètres > Contrôles). |
| 2026-12-20 | Personnage provisoire = capsule rouge | Remplacée plus tard par le vrai héros. Seul le nœud `Modele` tourne ; le corps physique ne tourne pas (la caméra ne tourne donc qu'avec la souris). |
| 2026-12-20 | Résolution de base 1920×1080, fenêtre agrandie | Modifiable plus tard. |

Toujours **non décidés** (placeholders) : nom du jeu, nom/histoire/apparence du héros, noms des royaumes, dons des ennemis.

---

## Fait

### 2026-12-23 : Le nouveau don (mémoire totale) — à tester par Milhane
- **Mémoire automatique** : répliques, conversations écoutées, documents lus. Exceptions : les politesses et les répliques du garde (`"banal": true` dans le JSON), pour ne pas encombrer le carnet. Un document est retenu ligne par ligne (0,25 s par ligne, `DUREE_LIGNE`) : dans une zone interdite, il faut donc rester quelques secondes. Ce délai est une proposition, à confirmer.
- **Mots qui résonnent** : dans `textes.csv`, un passage s'écrit `{identifiant:mots}` ; ses souvenirs liés (2 à 4) et les bons sont dans `"passages"` du nœud de dialogue. Souligné seulement si le héros connaît au moins un souvenir lié. Un passage sans `"bons"` est vrai : le contredire fait monter la méfiance (même chez la sœur, qui peut maintenant se fermer).
- **Contredire** : on clique sur le passage, puis on choisit parmi les souvenirs liés.
- **F marque** un souvenir (dialogue, écoute, document, carnet). Le **mur** n'affiche plus que les souvenirs marqués.
- **Carnet** : rangement par personne, lieu, sujet, ou marqués.
- Textes corrigés : greffier qui reconnaît son scribe, faux engagement, registre, lettre, pique au lieu du mousquet, citation de l'affiche qui ne donne plus la solution.
- Vérifié dans le cloud (touches et clics simulés, captures) : parcours complet sœur, avis, registre, greffier (deux aveux), écoute, carnet, mur, fermeture de la sœur. Le garde prend toujours le héros en pleine lecture de la lettre.

### 2026-12-23 : Fermeture des personnages, prompt de reprise
- Dialogues : dès que la méfiance atteint le maximum, drapeau `muet:<id>` : le PNJ affiche « Ne veut plus te parler » et E ne fait plus rien.
- Greffier : nouvelle réplique si on revient après ses aveux.
- `conception/prompt_reprise_session.md` : prompt à donner au début d'une nouvelle session.

### 2026-12-22 : Infiltration minimale
- `systemes/infiltration/zone_interdite.tscn` : zone où le scribe n'a rien à faire (marquage rouge au sol, point de sortie).
- `systemes/infiltration/garde.tscn` : garde qui fait sa ronde (pauses et regard qui balaie), vision en cône bloquée par les obstacles, portée réduite le soir et la nuit, détection plus lente si le héros est accroupi. Jauge de soupçon « ? » → « ! » au-dessus de sa tête ; pleine, il prend le héros : dialogue d'excuse puis retour à la sortie.
- Correctifs après le test de Milhane (« le garde ne cherche pas », « la nuit son champ de vision ne baisse pas ») : le garde a maintenant trois états (ronde → **alerte** : il s'arrête, te fixe et s'avance → **recherche** : il va où il t'a vu et regarde autour de lui, puis reprend sa ronde) ; il ne reste plus bloqué contre un obstacle ; son **champ de vision est affiché au sol** (12 m le jour, 8 m le soir, 4 m la nuit) et rougit avec le soupçon ; garde en jaune pour ne pas le confondre avec le héros.
- 2e retour de Milhane (« trop passif », « je pouvais être derrière lui », « il fait les mêmes mouvements », lettre prise sans souci) : le garde **entend** le héros qui bouge près de lui, même dans son dos (8 m en courant, 4 m en marchant, 1,3 m accroupi, rien immobile) et se retourne ; détection plus rapide, surtout à moins de 3 m ; ronde **imprévisible** (pauses de durée variable, regards au hasard, demi-tours soudains) ; **lire un document dans une zone interdite ne met plus le jeu en pause** : le garde continue sa ronde et peut te prendre en pleine lecture.
- 3e retour de Milhane (« ça marche mieux ») : le garde ne dit plus la même chose à chaque prise. 1re fois : « Qu'est-ce que tu fais là ? » ; 2e : « Je t'ai dit de partir ! » ; 3e et suivantes : dernier avertissement ; couverture grillée : « J'en parle au commandant ». Ses réponses aux excuses deviennent aussi plus méfiantes.
- Dialogues : effet `"ajouter"` (augmente un compteur, ex. `mefiance_garnison`).
- Interface : « Méfiance de la garnison : x / 4 » en haut à droite, puis « Couverture grillée ».
- Scène de test : « quartiers du commandant » à droite du terrain (caisse, paravent, bureau), avec une lettre compromettante sur le bureau.

### 2026-12-22 : Lecture de documents
- `systemes/enquete/lecteur_document.gd` (autoload `LecteurDocument`) : document affiché en grand façon parchemin, survol d'une ligne + F pour la mémoriser, E ou Échap pour le reposer.
- `systemes/enquete/document_lisible.tscn` : document posé dans le décor (E pour lire). Données dans `donnees/documents/*.json`.
- Duel verbal : « Contredire » accepte maintenant **plusieurs bons souvenirs**, chacun avec sa propre réaction (`"bons": { souvenir: nœud }`). Le greffier craque aussi devant la ligne « Déserteurs ce mois-ci : aucun » du registre.
- Scène de test : le registre de la garnison (10 lignes) est posé sur le gros cube.

### 2026-12-22 : Prototype « écoute discrète »
- `systemes/infiltration/conversation_ecoutable.tscn` : deux personnages qui discutent en boucle. De loin, bulle « … » ; dans la zone (7 m) sans être vu, répliques au-dessus de celui qui parle, mémorisables avec F ; repéré (trop près, ou dans leur champ de vision sans obstacle), ils se taisent (« Dégage d'ici ») puis reprennent plus tard.
- Joueur : **s'accroupir** avec C (plus lent, pas de saut, la tête passe sous une barrière basse). Sans animation : la capsule s'écrase.
- Dialogues : **débuts conditionnels** (un personnage parle autrement selon l'état de la partie). La sœur, une fois le greffier démasqué, remercie le héros et donne la piste (« derrière le grand mur, le soir… Vous pourrez peut-être y récolter des informations »).
- Scène de test : deux soldats derrière le grand mur, une barrière basse à leur droite pour se cacher.
- Correctifs après le test de Milhane : répliques en **sous-titres** en bas de l'écran (nom + texte, petit « … » au-dessus de celui qui parle), barrière en biais pour voir les deux soldats, caméra qui reste au-dessus d'une barrière basse quand on est accroupi.
- **Moments de la journée** : `EtatJeu.moment` (jour, soir, nuit) + `systemes/monde/eclairage_moment.gd` (soleil, ciel, brume en transition douce). Touche de test T. Les soldats ne sont là que **la nuit** (après la relève) (`moments` dans la conversation).

### 2026-12-22 : Prototype « mémoriser + duel verbal »
- `systemes/enquete/enquete.gd` réécrit : il ne gère plus que la **mémoire** (souvenirs fixés). Déductions automatiques supprimées.
- `systemes/enquete/detail_memorisable.tscn` : détail du décor à mémoriser avec F (remplace les indices ramassables, supprimés).
- `systemes/dialogues/boite_dialogue.tscn` (autoload `BoiteDialogue`) : dialogues en texte seul lus depuis `donnees/dialogues/*.json`, avec choix, phrases mémorisables (F), option « Contredire », jauge de méfiance, fermeture définitive.
- `systemes/dialogues/pnj.tscn` : PNJ provisoire (capsule colorée, nom au-dessus, E pour parler).
- `systemes/sauvegarde/etat_jeu.gd` (autoload `EtatJeu`) : drapeaux de la partie (méfiance, fermeture, aveux…), base de la future sauvegarde.
- Carnet simplifié : onglet « Souvenirs » + « Mur » (tableau visuel, fiches déplaçables, sans jugement).
- Scène de test : 3 détails (affiche, avis de désertion, registre sur le gros cube) et 2 PNJ (la sœur, le greffier qui ment deux fois).
- Vérifié dans le cloud : mémorisation d'un détail et de phrases, mauvais souvenir (méfiance), bons souvenirs (deux aveux, drapeau enregistré), deux erreurs (greffier fermé, y compris à la réouverture), captures d'écran.

### 2026-12-20 : Étape 3 (système d'enquête minimal)
- `systemes/enquete/enquete.gd` : gestionnaire chargé au démarrage (autoload `Enquete`) ; lit une enquête en JSON, retient les éléments connus, vérifie les liaisons. Une déduction peut être reliée à son tour (chaînes de raisonnement).
- `donnees/enquetes/enquete_test.json` : enquête factice (5 éléments dont une rumeur qui ne mène à rien, 3 déductions dont une de second niveau). Textes dans le CSV.
- `systemes/enquete/indice_ramassable.tscn` : objet à examiner avec E (invite « [E] Examiner »).
- `systemes/enquete/carnet.tscn` + `carnet.gd` + `mur_indices.gd` : le carnet (Tab), avec ses deux onglets. Interface construite par le code pour l'instant (prototype).
- Nouvelles touches : E (interagir), Tab (carnet).
- Vérifié dans le cloud : ramassage, liaison refusée, déduction, déduction déjà trouvée, chaîne de déductions, pause, captures d'écran du carnet et du mur.

### 2026-12-20 : Réglage du saut (retour de Milhane)
- Gravité ×1,3 en montée et ×1,9 en chute, force de saut 5,0 : saut d'environ 1 m, 0,77 s en l'air (avant : 1,27 m, environ 1 s). Réglable dans l'inspecteur du nœud Joueur.

### 2026-12-20 : Étape 1 (fondations)
- `systemes/joueur/joueur.tscn` + `joueur.gd` : capsule qui marche, court, saute, se déplace par rapport à la caméra, et se tourne dans le sens de la marche.
- `systemes/camera/camera_troisieme_personne.tscn` + `.gd` : caméra derrière l'épaule, tournée à la souris (angle vertical limité), qui se rapproche quand un mur la gêne (SpringArm3D). Échap libère la souris, un clic la reprend.
- `systemes/interface/aide_commandes.gd` : rappel des commandes à l'écran (textes dans le CSV).
- `scenes/test/terrain_test.tscn` : sol en damier, cubes, marches, pente, mur, piliers, soleil avec ombres, ciel. **C'est maintenant la scène lancée par F5.**
- Vérifié dans le cloud : déplacement, rotation de caméra, course, saut, caméra qui se rapproche derrière un mur, et rendu d'une image.
- L'ancien écran de démarrage reste dans `scenes/demarrage/` (n'est plus lancé).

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
- [x] **Étape 1** : validée. Retours de Milhane : vitesse de marche bonne, souris et touches OK, comportement de la caméra contre les murs conforme à ce qu'il veut, graphismes OK ; saut trop long → corrigé.
- [x] **Étape 2** : validée le 2026-12-20 (enquête v2 validée).
- [x] **Étape 3** : premier prototype testé (carnet + mur) ; mécanique remplacée par « mémoriser + duel verbal ».
- [x] **Duel verbal** : testé par Milhane le 2026-12-22 : « vraiment pas mal, avec un vrai potentiel ». Piste d'amélioration plus tard : rendre le moment où le personnage craque plus marquant (effet visuel ou sonore).
- [x] **Écoute discrète** : testée par Milhane le 2026-12-22 (« tout marche, il y a un potentiel »). Ses retours : voir les deux soldats depuis la cachette ; textes au-dessus des têtes qui se mélangent. Corrigé : sous-titres en bas de l'écran, barrière placée en biais, caméra plus haute en position accroupie. Discussion d'origine : Idées de Milhane : (1) un allié prévient le héros qu'une conversation a lieu (exemple : la sœur, après qu'on l'a aidée) ; (2) une touche pour se cacher (se plaquer contre un mur, se baisser derrière une barrière). Proposition : la sœur donne le lieu et le moment, avec l'aubergiste en solution payante de secours ; sur place, un repère visuel (bulle « … ») et un murmure sonore. Couverture simple : s'accroupir + se plaquer près des abris marqués, sans animation pour l'instant ; « s'allonger » plus tard.
- [x] Lecture de documents : testée par Milhane le 2026-12-22, tout fonctionne (« ça fait bien paniquer le greffier »). Remarque : des soldats qui boivent en service au coucher du soleil, c'est un peu bizarre (ou une marque d'incompétence) → décidé : ils boivent **la nuit, après la relève** (conversation déplacée à la nuit, phrase de la sœur modifiée).
- [ ] À ajuster avec les vrais graphismes : placement des soldats qui écoutent. Souhait de Milhane : un soldat face au mur, l'autre dos au mur, pour les voir tous les deux de profil depuis le côté (la barrière en biais lui plaisait moins que l'ancienne position).
- [ ] **Nouveau don : codé le 2026-12-23, en attente du test de Milhane.** Rappel de la demande : passer le prototype au **nouveau don** : enregistrement automatique de tout ce qui est vu, entendu et lu ; mots soulignés dans les répliques ; « Contredire » en désignant le passage faux, avec 2 à 4 souvenirs liés (mots-clés à ajouter dans les données) ; F devient marque-page ; carnet rangé par personne, lieu et sujet. Puis **combat minimal** (attaque, esquive, un ennemi), pensé comme plan B du final.
- [ ] Ensuite (ordre validé) : écoute discrète et moments de la journée → infiltration minimale → combat minimal → province 1 (avec pistes, écho mémoriel du meurtre, embuscade du convoi, falsification pour la fin).
- [ ] Plus tard (étape 3 bis ou habillage) : sauvegarder l'état de l'enquête, passer l'interface du carnet dans une scène éditable, l'habiller (papier, écriture).
- [ ] Plus tard : proposer le pipeline images IA vers modèles 3D, en cohérence avec le style C.

---

## Notes techniques

- Godot peut mettre un moment à afficher le contenu d'un dossier dans sa fenêtre « Importer » : attendre avant de conclure qu'il est vide.
- À l'ouverture, l'éditeur peut s'afficher sur l'onglet 3D même pour une scène 2D : c'est normal.

- Pour tester : télécharger le dépôt en ZIP sur GitHub (bouton vert « Code » > « Download ZIP », en choisissant la bonne branche), dézipper, puis dans Godot « Importer » > choisir `project.godot`.
- Branche de travail actuelle : `claude/nifty-hamilton-uw6bvo` (reprend tout `claude/friendly-noether-068w4n`).
- Lien du ZIP : https://github.com/Milhane062/mon-jeu/archive/refs/heads/claude/nifty-hamilton-uw6bvo.zip
