extends Node
## Gestionnaire de l'enquête (autoload, accessible partout sous le nom `Enquete`).
##
## Il tient la **mémoire totale du héros** : tout ce qu'il lit, entend ou
## examine est retenu automatiquement. Le joueur peut en plus **marquer** un
## souvenir (touche F) pour le retrouver plus vite : c'est un simple
## marque-page, jamais obligatoire.
##
## Un souvenir est un dictionnaire :
##   { id, type, titre, texte, citation, personnes: [], lieu, sujets: [] }
## Certains sont rédigés à la main (donnees/enquetes/), les autres sont
## fabriqués à partir des dialogues et des documents.
##
## Il ne s'occupe pas de l'affichage : le carnet l'écoute via des signaux.

## Émis quand le héros vient de retenir quelque chose (pour la notification).
signal retenu(etiquette: String)

## Longueur maximale du texte repris dans un titre fabriqué automatiquement.
const LONGUEUR_TITRE := 80

## Toutes les définitions de souvenirs, par identifiant.
var _definitions: Dictionary = {}
## Souvenirs du héros, dans l'ordre où il les a eus.
var connus: Array[String] = []
## Souvenirs marqués par le joueur, dans l'ordre.
var marques: Array[String] = []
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
	marques.clear()
	positions_mur.clear()
	for souvenir in donnees.get("souvenirs", []):
		_definitions[souvenir["id"]] = souvenir
	return true


## Ajoute une définition de souvenir pendant le jeu (une réplique, une ligne de
## document). Ne remplace pas une définition existante.
func definir_souvenir(id: String, definition_souvenir: Dictionary) -> void:
	if not _definitions.has(id):
		_definitions[id] = definition_souvenir


## Retient une phrase entendue. `source` est le dialogue ou la conversation,
## `replique` la phrase précise : ses étiquettes l'emportent sur celles de la source.
func retenir_paroles(id: String, nom: String, texte: String, source: Dictionary, replique: Dictionary) -> bool:
	definir_souvenir(id, {
		"id": id, "type": "paroles",
		"titre": titre_automatique(nom, texte),
		"texte": "« %s »" % texte,
		"citation": tr("SOUV_PAROLES_CITATION") % texte,
		"personnes": replique.get("personnes", source.get("personnes", [])),
		"lieu": source.get("lieu", ""),
		"sujets": replique.get("sujets", ["divers"]),
	})
	return retenir(id)


## « Le greffier : « début de la phrase… » »
func titre_automatique(origine: String, texte: String) -> String:
	var court := texte
	if texte.length() > LONGUEUR_TITRE:
		# On coupe au dernier espace, pour ne pas trancher un mot.
		court = texte.left(texte.rfind(" ", LONGUEUR_TITRE)) + "…"
	return tr("SOUV_AUTO_TITRE") % [origine, court]


## Retient un souvenir. Renvoie false s'il l'était déjà (ou s'il n'existe pas).
func retenir(id: String) -> bool:
	if not _definitions.has(id):
		push_error("Souvenir inconnu : %s" % id)
		return false
	if id in connus:
		return false
	connus.append(id)
	return true


## Fait apparaître la petite notification « Retenu : … ».
func annoncer(etiquette: String) -> void:
	retenu.emit(etiquette)


func est_connu(id: String) -> bool:
	return id in connus


func est_marque(id: String) -> bool:
	return id in marques


## Marque un souvenir connu, ou retire sa marque.
func basculer_marque(id: String) -> void:
	if id in marques:
		marques.erase(id)
	elif id in connus:
		marques.append(id)


## Définition d'un souvenir (voir le format en haut du fichier).
func definition(id: String) -> Dictionary:
	return _definitions.get(id, {})
