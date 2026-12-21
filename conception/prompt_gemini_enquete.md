# Prompt à donner à Gemini : idées de mécanique d'enquête

> Copier tout le texte sous la ligne ci-dessous et le coller dans Gemini.

---

Bonjour. Je crée seul un jeu vidéo 3D, avec l'aide d'une IA qui code pour moi (Claude). Je suis bloqué sur un point précis : **la mécanique d'enquête**. J'ai besoin que tu me proposes des idées **originales, amusantes et réalisables**, qui respectent **tout** ce qui est déjà décidé ci-dessous. Lis tout avant de répondre, n'oublie aucun élément, et ne remets pas en cause les décisions déjà prises : propose des idées qui s'y intègrent.

## 1. Contraintes de production (non négociables)

- **Une seule personne**, débutante en création de jeux, assistée par des IA. Tout doit être faisable par moi seul, sans équipe.
- **Budget zéro** : outils gratuits uniquement.
- Moteur : **Godot 4.8** (GDScript). PC Windows.
- Le jeu est construit **par petites étapes** : d'abord une seule province jouable de bout en bout, avant le reste. Une mécanique trop lourde à produire (beaucoup d'animations, de doublage, de cinématiques, de contenu unique) mettrait le projet en danger.
- **Aucune propriété intellectuelle existante** : tu peux citer des jeux comme références pour expliquer une idée, mais la mécanique proposée doit être adaptée et originale, pas une copie.

## 2. Le jeu

- Titre provisoire : « La Couronne Fendue ». Jeu d'**action-aventure et d'enquête** en 3D, solo, **vue à la troisième personne**.
- Monde **réaliste**, ambiance **sombre et épique**, graphismes **semi-réalistes stylisés**.
- **Époque :** type XVIe-XVIIe siècle. L'épée est l'arme principale ; il existe quelques pistolets et mousquets à un coup, rares, réservés aux officiers et à l'élite.
- Deux royaumes en guerre depuis des années (noms provisoires : Aldrenne, le pays du héros, qui perd la guerre ; Morvane, le pays ennemi).
- Le héros est un **espion** d'Aldrenne envoyé en Morvane. Sa mission de fond : affaiblir puis renverser le roi de Morvane.
- Thème central : **une guerre sans vrai méchant**, entretenue par un cycle de vengeance. Le héros a été traumatisé par une attaque de l'ennemi ; il découvrira peu à peu que l'ennemi ne faisait que répondre à une attaque antérieure de son propre pays.
- **Deux niveaux de morale :** à l'échelle locale, de vrais abuseurs (officiers corrompus, profiteurs) qu'on a plaisir à faire tomber ; à l'échelle globale, aucun camp n'est « le bon ».
- **Le joueur peut devenir le méchant** : il existe un suivi de dérive morale. Les choix coûtent toujours quelque chose, le jeu ne fait pas la morale, il y aura plusieurs fins.
- Structure en **provinces** : chacune est un arc (un lieu, un secret, une population, une ambiance visuelle, un boss), reliées par une carte du front.
- Ordre de priorité des piliers : **1) enquête, 2) combat et capacités, 3) beaux graphismes.** Autres piliers : infiltration et social (fausses identités, déguisements, mensonges, réputation).

## 3. Le héros

- **Très intelligent, très fier** : fier de son pays et de lui-même. C'est un espion méthodique : en arrivant dans un lieu, il **observe et analyse avant d'agir**, il ne sait pas où il met les pieds.
- **Fort au combat**, à l'épée (combat dynamique au corps à corps, détaillé plus tard).
- **Son don : la mémoire parfaite.** Il retient tout ce qu'il voit ou entend et peut « rejouer » un souvenir pour y chercher un détail qu'il avait manqué. Il se souvient des faits mais ne les interprète pas (un faux document reste faux). Coût : il n'oublie rien, ni ses traumatismes ni ses crimes ; ses souvenirs pèsent plus lourd quand sa morale dérive.
- **Règle des dons dans le monde :** au départ, lui et son roi le croient unique. Il découvrira que 2 ou 3 personnes au plus, dans tout le jeu, ont aussi un don. Les capacités sont **réalistes, limitées, avec un coût** : pas de magie, pas de pouvoirs spectaculaires.
- Règle importante : **le don doit servir l'enquête sans la résoudre à la place du joueur.**
- Ton : **sombre avec des respirations** (moments calmes et humains, humour sec venant de sa fierté). En espion, il fait semblant d'apprécier les gens… et finit parfois par s'attacher à certains.

## 4. La première province (déjà écrite et validée)

- **Lieu :** une ville de garnison de Morvane, près du front. Pluie, boue, bois sombre, lanternes. Un camp de réfugiés à la lisière. Le héros y arrive sous une fausse identité.
- **Sa mission officielle ici : le renseignement** (savoir ce que vaut réellement cette garnison).
- **L'accroche :** un réfugié accuse publiquement le commandant de la garnison de **détourner les rations** des réfugiés. Le commandant l'abat froidement d'un coup de pistolet, en pleine rue, sans se cacher. Le lendemain, une affiche prétend qu'il « s'est défendu contre un agresseur ». Le héros a tout vu (c'est aussi l'introduction de son don de mémoire). Naît alors son **désir personnel de tuer le commandant**, qui entre en conflit avec sa mission (rester discret).
- **La vérité cachée :** le commandant revend les rations à l'aubergiste. Surtout, quand des soldats meurent au front, il ne déclare pas leur mort : il **enrôle de force des réfugiés** sous le nom des morts et les envoie en première ligne. Les effectifs restent complets sur le papier et il empoche la solde. Au camp, on prétend que les disparus ont « déserté » (faux avis de désertion rédigés par le greffier).
- **Ce que le héros peut en faire :** c'est une **information stratégique** (la garnison est bien plus faible qu'elle ne le paraît) qu'il peut transmettre à son roi. Dilemme : si Aldrenne attaque ici, ce sont d'abord les réfugiés enrôlés qui mourront.
- **Les 8 personnages :** le commandant (cible, sans don, un officier parmi d'autres) ; le réfugié assassiné ; sa sœur (veut se venger, alliée imprudente ; son fils a disparu et ne sait pas écrire) ; le greffier (complice sympathique qui croit aider : « à l'armée au moins ils mangent ») ; le sergent recruteur (homme de main, conduit les convois de nuit) ; le jeune soldat (témoin du meurtre, lui-même réfugié enrôlé sous le nom d'un mort) ; l'aubergiste (informateur qui vend ses informations à tout le monde et achète en secret les rations volées) ; l'inspecteur de l'armée (vient compter les soldats, profite lui aussi du système).
- **Les preuves et contradictions prévues :** le souvenir du meurtre (réfugié désarmé) contre l'affiche « légitime défense » ; des avis de désertion signés contre des réfugiés qui ne savent pas écrire ; l'écriture du greffier ; l'auberge bien approvisionnée contre le camp affamé ; le registre de la garnison (effectifs complets) contre la liste des disparus ; le convoi de nuit vers le front ; le livre de comptes du commandant (qui révèle aussi ses habitudes : où et quand il est seul).
- **Les choix du joueur :** que transmettre au roi (tout, mentir, une version partielle) ; que faire du commandant (le tuer discrètement, le laisser vivre pour rester caché, le faire chanter) ; facultatif : le sort du greffier.
- **Difficulté voulue pour cette première province :** il faut réfléchir, mais **pas trop dur**. Pas de fausse piste ajoutée, pas de blocage.

## 5. Ce qui a déjà été essayé ou proposé, et pourquoi ça ne me plaît pas

- **Prototype testé :** on ramasse des indices, ils vont dans un carnet ; on relie deux éléments (dans une liste ou sur un mur d'indices avec des fils rouges) ; si la paire est juste, le jeu affiche une déduction toute écrite. **Problème :** c'est le jeu qui trouve la conclusion à ma place, et on peut tout essayer au hasard.
- **Propositions suivantes que je n'ai pas aimées :** des phrases à trous à compléter avec des mots-clés tirés des indices ; des questions ouvertes auxquelles on répond en présentant une personne et une preuve ; un mélange des deux, avec le mur comme brouillon libre.
- **Mon ressenti :** ces mécaniques d'enquête me paraissent **ennuyeuses**, pas assez **amusantes**. Ce n'est pas qu'elles sont trop simples : elles ne m'enchantent pas. J'ai l'impression de remplir des menus plutôt que de vivre une enquête d'espion.

## 6. Ce que je te demande

Propose-moi **3 à 5 idées de mécaniques d'enquête vraiment différentes** les unes des autres. Pour **chaque** idée, donne :

1. **Le principe** en deux ou trois phrases simples.
2. **Ce que fait concrètement le joueur**, manette ou clavier en main (des actions, pas seulement des menus).
3. **Un exemple joué dans la première province** décrite plus haut (par exemple : découvrir que les avis de désertion sont faux, ou découvrir le convoi de nuit).
4. **Comment la mémoire parfaite y sert sans donner la réponse.**
5. **Le lien avec l'espionnage, l'infiltration, le combat, la fierté du héros et la dérive morale**, quand il y en a un.
6. **Pourquoi c'est amusant** : la tension, le risque, le plaisir de comprendre par soi-même.
7. **Ce qui empêche de tout résoudre au hasard.**
8. **La faisabilité pour une personne seule dans Godot** : facile, moyen ou difficile, et ce qui coûterait le plus de travail (animations, dialogues, interface…). Sois honnête.
9. **Les risques** (ennui sur la durée, injustice, trop dur, trop facile…).

Tu peux aussi proposer de **combiner** plusieurs idées. Termine par celle que tu recommandes, et pourquoi.

Réponds en français, de façon claire, sans jargon inutile (et quand tu utilises un terme technique, explique-le en une phrase).
