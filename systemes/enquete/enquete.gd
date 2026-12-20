extends Node
## Gestionnaire de l'enquête (chargé automatiquement au démarrage : « autoload »,
## accessible partout sous le nom `Enquete`).
##
## Il lit les données d'une enquête (fichier JSON dans donnees/enquetes/),
## retient ce que le joueur a découvert, et vérifie les liaisons qu'il tente.
## Il ne sait rien de l'affichage : le carnet l'écoute via des signaux.
##
## Vocabulaire :
## - un « élément » : un indice, un document, un témoignage, un souvenir…
## - une « déduction » : ce qu'on obtient en reliant deux éléments qui vont
##   ensemble. Une déduction devient elle-même un élément, qu'on peut relier
##   à son tour (cela permet des chaînes de raisonnement).

## Émis quand un nouvel élément entre dans le carnet.
signal element_ajoute(id: String)
## Émis quand le joueur trouve une nouvelle déduction.
signal deduction_trouvee(id: String)

## Résultats possibles d'une tentative de liaison.
enum Resultat { NOUVELLE_DEDUCTION, DEJA_TROUVEE, AUCUNE }

## Toutes les définitions (éléments et déductions), par identifiant.
var _definitions: Dictionary = {}
## Les règles de déduction : liste de { id, a, b }.
var _regles: Array = []
## Identifiants connus du joueur, dans l'ordre de découverte.
var connus: Array[String] = []
## Positions des fiches sur le mur d'indices (identifiant -> Vector2).
var positions_mur: Dictionary = {}


## Charge une enquête depuis un fichier JSON et remet tout à zéro.
func charger(chemin: String) -> bool:
	var contenu := FileAccess.get_file_as_string(chemin)
	var donnees = JSON.parse_string(contenu)
	if typeof(donnees) != TYPE_DICTIONARY:
		push_error("Enquête illisible : %s" % chemin)
		return false

	_definitions.clear()
	_regles.clear()
	connus.clear()
	positions_mur.clear()

	for element in donnees.get("elements", []):
		element["deduction"] = false
		_definitions[element["id"]] = element
	for deduction in donnees.get("deductions", []):
		deduction["deduction"] = true
		deduction["type"] = "deduction"
		_definitions[deduction["id"]] = deduction
		_regles.append(deduction)

	# Vérification des données : chaque déduction doit relier des éléments existants.
	for regle in _regles:
		for cle in ["a", "b"]:
			if not _definitions.has(regle[cle]):
				push_error("Déduction « %s » : élément inconnu « %s »" % [regle["id"], regle[cle]])
	return true


## Ajoute un élément au carnet. Renvoie false s'il y était déjà.
func ajouter_element(id: String) -> bool:
	if not _definitions.has(id):
		push_error("Élément d'enquête inconnu : %s" % id)
		return false
	if id in connus:
		return false
	connus.append(id)
	element_ajoute.emit(id)
	return true


## Tente de relier deux éléments connus. Renvoie { resultat, id }.
func tenter_liaison(a: String, b: String) -> Dictionary:
	for regle in _regles:
		var correspond: bool = (regle["a"] == a and regle["b"] == b) \
				or (regle["a"] == b and regle["b"] == a)
		if not correspond:
			continue
		if regle["id"] in connus:
			return { "resultat": Resultat.DEJA_TROUVEE, "id": regle["id"] }
		connus.append(regle["id"])
		deduction_trouvee.emit(regle["id"])
		return { "resultat": Resultat.NOUVELLE_DEDUCTION, "id": regle["id"] }
	return { "resultat": Resultat.AUCUNE, "id": "" }


## Renvoie la définition d'un élément ou d'une déduction.
func definition(id: String) -> Dictionary:
	return _definitions.get(id, {})


## Pour une déduction : les deux éléments dont elle provient.
func parents_de(id: String) -> Array:
	var def := definition(id)
	if def.get("deduction", false):
		return [def["a"], def["b"]]
	return []


## Indique si l'identifiant est une déduction.
func est_deduction(id: String) -> bool:
	return definition(id).get("deduction", false)
