extends CanvasLayer
## Boîte de dialogue (autoload `BoiteDialogue`), en texte seul.
##
## Un dialogue est décrit dans un fichier JSON (donnees/dialogues/) sous forme
## de « nœuds » : une réplique, puis soit « Continuer », soit des choix.
##
## Un dialogue peut commencer différemment selon l'état de la partie
## (« debuts_conditionnels »).
##
## Mécaniques :
## - **Mémoire totale** : chaque réplique est retenue automatiquement (sauf les
##   politesses, notées « banal »). F marque la réplique affichée.
## - **Mots qui résonnent** : les passages liés à des souvenirs du héros sont
##   soulignés, qu'ils soient vrais ou faux. Le don dit « tu sais quelque
##   chose là-dessus », jamais « il ment ».
## - **Contredire** : le joueur désigne le passage qu'il croit faux, puis
##   choisit parmi les souvenirs liés (4 au maximum). Le bon souvenir fait
##   craquer le personnage ; un mauvais fait monter sa **méfiance**. Méfiance
##   au maximum : il se ferme pour de bon (retenu dans EtatJeu).
##
## Dans le JSON, un nœud peut avoir :
##   "passages": { "<id>": { "souvenirs": [...], "bons": { souvenir: nœud } } }
## Sans "bons", le passage est vrai : le contredire est toujours une erreur.
##
## Le jeu est en pause pendant un dialogue.
## L'interface est construite par le code (prototype, habillage plus tard).

signal dialogue_termine(id_dialogue: String)

const Passages := preload("res://systemes/dialogues/passages.gd")

var _donnees: Dictionary = {}
var _id_noeud: String = ""
var _actif := false
var _souvenir_de_la_ligne: String = ""
## Passage que le joueur est en train de contredire.
var _passage: String = ""
## Vrai si ce dialogue a appris quelque chose au héros (pour la notification).
var _a_retenu := false

var _panneau: PanelContainer
var _nom: Label
var _texte: RichTextLabel
var _invite_memoire: Label
var _mefiance: Label
var _boutons: HBoxContainer


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_construire_interface()
	_panneau.visible = false


## Ouvre le dialogue décrit par ce fichier JSON.
func ouvrir(chemin: String) -> void:
	var donnees = JSON.parse_string(FileAccess.get_file_as_string(chemin))
	if typeof(donnees) != TYPE_DICTIONARY:
		push_error("Dialogue illisible : %s" % chemin)
		return
	_donnees = donnees
	_actif = true
	_a_retenu = false
	_panneau.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_aller(_noeud_de_depart())


## Choisit le nœud de départ : fermé, sinon le premier « début conditionnel »
## dont le drapeau est vrai (ex. la sœur parle autrement une fois qu'on l'a
## aidée), sinon le début normal.
func _noeud_de_depart() -> String:
	if _est_ferme():
		return _donnees["ferme"]
	for condition in _donnees.get("debuts_conditionnels", []):
		if EtatJeu.lire(condition["si"], false):
			return condition["noeud"]
	return _donnees["debut"]


## Vrai si ce personnage refuse désormais de parler au héros (il s'est fermé).
static func est_muet(id_dialogue: String) -> bool:
	return EtatJeu.lire("muet:%s" % id_dialogue, false)


func est_actif() -> bool:
	return _actif


func _fermer() -> void:
	_actif = false
	_panneau.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if _a_retenu:
		Enquete.annoncer(tr(_donnees["nom"]))
	dialogue_termine.emit(_donnees.get("id", ""))


func _unhandled_input(event: InputEvent) -> void:
	if not _actif:
		return
	if event.is_action_pressed("memoriser") and _souvenir_de_la_ligne != "":
		Enquete.basculer_marque(_souvenir_de_la_ligne)
		_maj_invite_memoire()
		get_viewport().set_input_as_handled()


# --- Navigation dans le dialogue --------------------------------------------

func _noeud() -> Dictionary:
	return _donnees["noeuds"][_id_noeud]


func _aller(id: String) -> void:
	_id_noeud = id
	var noeud := _noeud()
	if noeud.has("drapeau"):
		EtatJeu.ecrire(noeud["drapeau"], true)
	# « ajouter » : augmente des compteurs (ex. méfiance de la garnison).
	for compteur in noeud.get("ajouter", {}):
		EtatJeu.ecrire(compteur, int(EtatJeu.lire(compteur, 0)) + int(noeud["ajouter"][compteur]))
	_retenir_replique(noeud)
	_montrer_noeud()


## Mémoire totale : la réplique est retenue dès qu'elle est entendue.
func _retenir_replique(noeud: Dictionary) -> void:
	if _donnees.get("banal", false) or noeud.get("banal", false):
		return
	if Enquete.retenir_paroles(_id_souvenir(noeud), tr(_donnees["nom"]),
			Passages.texte_simple(tr(noeud["texte"])), _donnees, noeud):
		_a_retenu = true


func _id_souvenir(noeud: Dictionary) -> String:
	return noeud.get("souvenir", "%s:%s" % [_donnees["id"], _id_noeud])


## Affiche le nœud actuel et ses boutons (sans rejouer ses effets).
func _montrer_noeud() -> void:
	var noeud := _noeud()
	var resonnent := _passages_qui_resonnent()
	var id_souvenir := _id_souvenir(noeud)
	_afficher(tr(_donnees["nom"]), Passages.mettre_en_forme(tr(noeud["texte"]), resonnent, false),
			id_souvenir if Enquete.est_connu(id_souvenir) else "")
	_vider_boutons()

	if noeud.has("choix"):
		for choix in noeud["choix"]:
			_ajouter_bouton(tr(choix["texte"]), _aller.bind(choix["vers"]))
	elif noeud.get("fin", false):
		_ajouter_bouton(tr("DLG_TERMINER"), _fermer)
	else:
		_ajouter_bouton(tr("DLG_CONTINUER"), _aller.bind(noeud["suite"]))

	if not resonnent.is_empty() and not _est_ferme():
		_ajouter_bouton(tr("DLG_CONTREDIRE"), _choisir_passage)
		_mefiance.text = tr("DLG_MEFIANCE") % [_niveau_mefiance(), _donnees["mefiance_max"]]
	else:
		_mefiance.text = ""


## Souvenirs du héros liés à un passage de la réplique actuelle.
func _souvenirs_lies(passage: String) -> Array:
	return _noeud()["passages"][passage]["souvenirs"].filter(Enquete.est_connu)


## Passages de la réplique sur lesquels le héros sait quelque chose.
func _passages_qui_resonnent() -> Array:
	return _noeud().get("passages", {}).keys().filter(
			func(passage): return not _souvenirs_lies(passage).is_empty())


## Contredire, 1re étape : les passages soulignés deviennent cliquables.
func _choisir_passage() -> void:
	_afficher(tr(_donnees["nom"]),
			Passages.mettre_en_forme(tr(_noeud()["texte"]), _passages_qui_resonnent(), true), "")
	_invite_memoire.text = tr("DLG_CHOISIR_PASSAGE")
	_vider_boutons()
	_ajouter_bouton(tr("DLG_ANNULER"), _montrer_noeud)


## Contredire, 2e étape : seuls les souvenirs liés au passage remontent.
func _sur_passage_clique(passage: Variant) -> void:
	_passage = str(passage)
	var texte := tr(_noeud()["texte"])
	_afficher(tr(_donnees["nom"]), Passages.mettre_en_forme(texte, [_passage], false), "")
	_invite_memoire.text = tr("DLG_CHOISIR_SOUVENIR") % Passages.mots(texte, _passage)
	_vider_boutons()
	var colonne := VBoxContainer.new()
	colonne.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_boutons.add_child(colonne)
	for id in _souvenirs_lies(_passage):
		var bouton := Button.new()
		bouton.text = tr(Enquete.definition(id)["titre"])
		bouton.alignment = HORIZONTAL_ALIGNMENT_LEFT
		bouton.add_theme_font_size_override("font_size", 20)
		bouton.pressed.connect(_citer.bind(id))
		colonne.add_child(bouton)
	var annuler := Button.new()
	annuler.text = tr("DLG_ANNULER")
	annuler.add_theme_font_size_override("font_size", 20)
	annuler.pressed.connect(_choisir_passage)
	colonne.add_child(annuler)


## Le héros cite le souvenir choisi, à voix haute.
func _citer(id: String) -> void:
	_afficher(tr("HEROS_NOM_AFFICHE"), tr(Enquete.definition(id)["citation"]), "")
	_vider_boutons()
	_ajouter_bouton(tr("DLG_CONTINUER"), _resoudre.bind(id))


func _resoudre(id: String) -> void:
	# « bons » : plusieurs souvenirs peuvent faire craquer le personnage,
	# chacun menant à sa propre réaction.
	var bons: Dictionary = _noeud()["passages"][_passage].get("bons", {})
	if bons.has(id):
		_aller(bons[id])
		return
	# Mauvais souvenir : la méfiance monte.
	var niveau := _niveau_mefiance() + 1
	EtatJeu.ecrire(_cle("mefiance"), niveau)
	if niveau >= int(_donnees["mefiance_max"]):
		# Règle commune à tous les personnages : méfiance au maximum, il
		# t'envoie balader, et on ne peut plus jamais lui parler.
		EtatJeu.ecrire(_cle("ferme"), true)
		EtatJeu.ecrire(_cle("muet"), true)
		_aller(_donnees["ferme"])
		return
	var reactions: Array = _donnees["reactions_echec"]
	_afficher(tr(_donnees["nom"]), tr(reactions[(niveau - 1) % reactions.size()]), "")
	_vider_boutons()
	_ajouter_bouton(tr("DLG_CONTINUER"), _montrer_noeud)
	_mefiance.text = tr("DLG_MEFIANCE") % [niveau, _donnees["mefiance_max"]]


func _cle(nom: String) -> String:
	return "%s:%s" % [nom, _donnees["id"]]


func _niveau_mefiance() -> int:
	return int(EtatJeu.lire(_cle("mefiance"), 0))


func _est_ferme() -> bool:
	return EtatJeu.lire(_cle("ferme"), false)


# --- Affichage ----------------------------------------------------------------

func _afficher(nom: String, texte: String, souvenir_id: String) -> void:
	_nom.text = nom
	_texte.text = texte
	_souvenir_de_la_ligne = souvenir_id
	_maj_invite_memoire()


func _maj_invite_memoire() -> void:
	if _souvenir_de_la_ligne == "":
		_invite_memoire.text = ""
	elif Enquete.est_marque(_souvenir_de_la_ligne):
		_invite_memoire.text = tr("INVITE_MARQUE")
	else:
		_invite_memoire.text = tr("INVITE_MARQUER")


func _vider_boutons() -> void:
	for enfant in _boutons.get_children():
		enfant.queue_free()


func _ajouter_bouton(texte: String, action: Callable) -> void:
	var bouton := Button.new()
	bouton.text = texte
	bouton.add_theme_font_size_override("font_size", 20)
	bouton.pressed.connect(action)
	_boutons.add_child(bouton)


func _construire_interface() -> void:
	_panneau = PanelContainer.new()
	_panneau.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_panneau.offset_left = 120
	_panneau.offset_right = -120
	_panneau.offset_top = -430
	_panneau.offset_bottom = -30
	var fond := StyleBoxFlat.new()
	fond.bg_color = Color(0.08, 0.07, 0.07, 0.94)
	fond.set_content_margin_all(22)
	fond.set_corner_radius_all(6)
	fond.border_color = Color(0.72, 0.58, 0.23, 0.6)
	fond.set_border_width_all(2)
	_panneau.add_theme_stylebox_override("panel", fond)
	add_child(_panneau)

	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 12)
	_panneau.add_child(colonne)

	var entete := HBoxContainer.new()
	colonne.add_child(entete)
	_nom = Label.new()
	_nom.add_theme_font_size_override("font_size", 24)
	_nom.add_theme_color_override("font_color", Color(0.72, 0.58, 0.23))
	_nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	entete.add_child(_nom)
	_mefiance = Label.new()
	_mefiance.add_theme_font_size_override("font_size", 20)
	_mefiance.add_theme_color_override("font_color", Color(0.85, 0.4, 0.35))
	entete.add_child(_mefiance)

	_texte = RichTextLabel.new()
	_texte.bbcode_enabled = true
	_texte.custom_minimum_size = Vector2(0, 72)  # deux lignes toujours visibles
	_texte.meta_underlined = false
	_texte.add_theme_font_size_override("normal_font_size", 24)
	_texte.meta_clicked.connect(_sur_passage_clique)
	_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texte.size_flags_vertical = Control.SIZE_EXPAND_FILL
	colonne.add_child(_texte)

	_invite_memoire = Label.new()
	_invite_memoire.add_theme_font_size_override("font_size", 18)
	_invite_memoire.add_theme_color_override("font_color", Color(0.6, 0.75, 0.95))
	colonne.add_child(_invite_memoire)

	_boutons = HBoxContainer.new()
	_boutons.add_theme_constant_override("separation", 16)
	colonne.add_child(_boutons)
