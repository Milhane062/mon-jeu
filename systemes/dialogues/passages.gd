extends RefCounted
## Outil pour les répliques à « passages ».
##
## Dans localisation/textes.csv, un passage qui peut « résonner » avec les
## souvenirs du héros s'écrit {identifiant:mots affichés}, par exemple :
##   « Il {signature:a signé lui-même}, puis il {desertion:a déserté}. »
## Les souvenirs liés à chaque passage sont dans le fichier du dialogue.

const COULEUR_CHOIX := "#d9b34a"


static func _motif() -> RegEx:
	return RegEx.create_from_string("\\{(\\w+):([^}]*)\\}")


## Le texte sans les repères, tel qu'on l'entend.
static func texte_simple(texte: String) -> String:
	return _motif().sub(texte, "$2", true)


## Les mots affichés d'un passage.
static func mots(texte: String, id: String) -> String:
	for trouve in _motif().search_all(texte):
		if trouve.get_string(1) == id:
			return trouve.get_string(2)
	return ""


## Texte mis en forme (BBCode, les balises de mise en forme de Godot) : les
## passages de `resonnent` sont soulignés, et cliquables si `cliquables`.
static func mettre_en_forme(texte: String, resonnent: Array, cliquables: bool) -> String:
	var resultat := ""
	var position := 0
	for trouve in _motif().search_all(texte):
		resultat += _proteger(texte.substr(position, trouve.get_start() - position))
		var id := trouve.get_string(1)
		var affiche := _proteger(trouve.get_string(2))
		if id in resonnent:
			affiche = "[u]%s[/u]" % affiche
			if cliquables:
				affiche = "[url=%s][color=%s]%s[/color][/url]" % [id, COULEUR_CHOIX, affiche]
		resultat += affiche
		position = trouve.get_end()
	return resultat + _proteger(texte.substr(position))


static func _proteger(texte: String) -> String:
	return texte.replace("[", "[lb]")
