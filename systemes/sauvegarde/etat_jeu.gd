extends Node
## État de la partie (autoload `EtatJeu`) : tout ce dont le jeu doit se
## souvenir (méfiance d'un personnage, porte ouverte, choix faits…).
##
## Ce sont de simples « drapeaux » : un nom -> une valeur.
## Plus tard, la sauvegarde n'aura qu'à enregistrer ce dictionnaire.

## Émis quand on passe au jour, au soir ou à la nuit.
signal moment_change(moment: String)

## Les trois moments de la journée, dans l'ordre.
const MOMENTS := ["jour", "soir", "nuit"]

var drapeaux: Dictionary = {}
## Moment actuel de la journée (pas de vraie horloge : trois états).
var moment: String = "jour"


func lire(nom: String, defaut = null):
	return drapeaux.get(nom, defaut)


func ecrire(nom: String, valeur) -> void:
	drapeaux[nom] = valeur


## Change le moment de la journée (plus tard : dormir à l'auberge, fin de mission…).
func changer_moment(nouveau: String) -> void:
	if nouveau == moment or not nouveau in MOMENTS:
		return
	moment = nouveau
	moment_change.emit(moment)


## Passe au moment suivant (jour -> soir -> nuit -> jour). Sert aux tests.
func moment_suivant() -> void:
	changer_moment(MOMENTS[(MOMENTS.find(moment) + 1) % MOMENTS.size()])
