extends Node
## État de la partie (autoload `EtatJeu`) : tout ce dont le jeu doit se
## souvenir (méfiance d'un personnage, porte ouverte, choix faits…).
##
## Ce sont de simples « drapeaux » : un nom -> une valeur.
## Plus tard, la sauvegarde n'aura qu'à enregistrer ce dictionnaire.

var drapeaux: Dictionary = {}


func lire(nom: String, defaut = null):
	return drapeaux.get(nom, defaut)


func ecrire(nom: String, valeur) -> void:
	drapeaux[nom] = valeur
