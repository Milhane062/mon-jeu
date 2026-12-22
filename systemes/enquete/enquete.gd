extends Node
## Gestionnaire de l'enquête (autoload, accessible partout sous le nom `Enquete`).
##
## Il tient la **mémoire du héros** : la liste des souvenirs qu'il a « fixés »
## avec la touche F (un détail vu dans le décor, une phrase entendue…).
## Ces souvenirs servent ensuite d'armes dans les dialogues (« Contredire »).
##
## Il lit les définitions des souvenirs dans un fichier JSON (donnees/enquetes/).
## Il ne s'occupe pas de l'affichage : le carnet l'écoute via un signal.
## (Les « pistes », questions-objectifs du héros, viendront plus tard ici.)

## Émis quand un nouveau souvenir est fixé.
signal souvenir_ajoute(id: String)

## Toutes les définitions de souvenirs, par identifiant.
var _definitions: Dictionary = {}
## Souvenirs fixés par le joueur, dans l'ordre.
var connus: Array[String] = []
## Positions des fiches sur le mur (identifiant -> Vector2).
var positions_mur: Dictionary = {}


## Charge les définitions d'une enquête depuis un fichier JSON et remet tout à zéro.
func charger(chemin: String) -> bool:
	var donnees = JSON.parse_string(FileAccess.get_file_as_string(chemin))
	if typeof(donnees) != TYPE_DICTIONARY:
		push_error("Enquête illisible : %s" % chemin)
		return false
	_definitions.clear()
	connus.clear()
	positions_mur.clear()
	for souvenir in donnees.get("souvenirs", []):
		_definitions[souvenir["id"]] = souvenir
	return true


## Ajoute une définition de souvenir pendant le jeu (ex. une ligne de document
## lue à l'écran). Ne remplace pas une définition existante.
func definir_souvenir(id: String, definition_souvenir: Dictionary) -> void:
	if not _definitions.has(id):
		_definitions[id] = definition_souvenir


## Fixe un souvenir. Renvoie false s'il l'était déjà (ou s'il n'existe pas).
func ajouter_souvenir(id: String) -> bool:
	if not _definitions.has(id):
		push_error("Souvenir inconnu : %s" % id)
		return false
	if id in connus:
		return false
	connus.append(id)
	souvenir_ajoute.emit(id)
	return true


func est_connu(id: String) -> bool:
	return id in connus


## Définition d'un souvenir : { id, type, titre, texte, citation }.
func definition(id: String) -> Dictionary:
	return _definitions.get(id, {})
