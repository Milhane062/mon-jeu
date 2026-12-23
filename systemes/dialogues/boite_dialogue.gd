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
## - **Mémoriser (F)** : si la réplique affichée est marquée « memorisable »,
##   le joueur peut la fixer comme souvenir.
## - **Contredire** : sur certaines répliques (des mensonges), le joueur peut
##   citer un de ses souvenirs. Le bon souvenir fait craquer le personnage ;
##   un mauvais fait monter sa **méfiance**. Méfiance au maximum : il se ferme
##   (pour de bon, l'information est retenue dans EtatJeu).
##
## Le jeu est en pause pendant un dialogue.
## L'interface est construite par le code (prototype, habillage plus tard).

signal dialogue_termine(id_dialogue: String)

var _donnees: Dictionary = {}
var _id_noeud: String = ""
var _actif := false
var _souvenir_de_la_ligne: String = ""

var _panneau: PanelContainer
var _nom: Label
var _texte: Label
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
	_panneau.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_aller(_noeud_de_depart())


## Choisit le nœud de départ : fermé, sinon le premier « début conditionnel »
## dont le drapeau est vrai (ex. la sœur parle autrement une fois qu'on l'a
## aidée), sinon le début normal.
func _noeud_de_depart() -> String:
	if _est_ferme():
		# Règle commune à tous les personnages : une fois fermé, il t'envoie
		# balader une dernière fois si tu reviens, puis il ne te parle plus.
		EtatJeu.ecrire(_cle("muet"), true)
		return _donnees.get("ferme_retour", _donnees["ferme"])
	for condition in _donnees.get("debuts_conditionnels", []):
		if EtatJeu.lire(condition["si"], false):
			return condition["noeud"]
	return _donnees["debut"]


## Vrai si ce personnage refuse désormais de parler au héros.
## (Il s'est fermé, puis t'a envoyé balader une dernière fois.)
static func est_muet(id_dialogue: String) -> bool:
	return EtatJeu.lire("muet:%s" % id_dialogue, false)


func est_actif() -> bool:
	return _actif


func _fermer() -> void:
	_actif = false
	_panneau.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	dialogue_termine.emit(_donnees.get("id", ""))


func _unhandled_input(event: InputEvent) -> void:
	if not _actif:
		return
	if event.is_action_pressed("memoriser") and _souvenir_de_la_ligne != "":
		Enquete.ajouter_souvenir(_souvenir_de_la_ligne)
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
	_afficher(tr(_donnees["nom"]), tr(noeud["texte"]), noeud.get("memorisable", ""))
	_vider_boutons()

	if noeud.has("choix"):
		for choix in noeud["choix"]:
			_ajouter_bouton(tr(choix["texte"]), _aller.bind(choix["vers"]))
	elif noeud.get("fin", false):
		_ajouter_bouton(tr("DLG_TERMINER"), _fermer)
	else:
		_ajouter_bouton(tr("DLG_CONTINUER"), _aller.bind(noeud["suite"]))

	if noeud.has("contredire") and not _est_ferme():
		_ajouter_bouton(tr("DLG_CONTREDIRE"), _proposer_souvenirs)
		_mefiance.text = tr("DLG_MEFIANCE") % [_niveau_mefiance(), _donnees["mefiance_max"]]
	else:
		_mefiance.text = ""


## Affiche la liste des souvenirs que le joueur peut citer.
func _proposer_souvenirs() -> void:
	_vider_boutons()
	_texte.text = tr("DLG_CHOISIR_SOUVENIR")
	_nom.text = ""
	_souvenir_de_la_ligne = ""
	_maj_invite_memoire()
	# Liste déroulante, pour le jour où le héros aura beaucoup de souvenirs.
	var defilement := ScrollContainer.new()
	defilement.custom_minimum_size = Vector2(700, 150)
	defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_boutons.add_child(defilement)
	var colonne := VBoxContainer.new()
	colonne.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defilement.add_child(colonne)
	if Enquete.connus.is_empty():
		var vide := Label.new()
		vide.text = tr("DLG_AUCUN_SOUVENIR")
		colonne.add_child(vide)
	for id in Enquete.connus:
		var bouton := Button.new()
		bouton.text = tr(Enquete.definition(id)["titre"])
		bouton.alignment = HORIZONTAL_ALIGNMENT_LEFT
		bouton.add_theme_font_size_override("font_size", 20)
		bouton.pressed.connect(_citer.bind(id))
		colonne.add_child(bouton)
	var annuler := Button.new()
	annuler.text = tr("DLG_ANNULER")
	annuler.add_theme_font_size_override("font_size", 20)
	annuler.pressed.connect(_aller.bind(_id_noeud))
	colonne.add_child(annuler)


## Le héros cite le souvenir choisi, à voix haute.
func _citer(id: String) -> void:
	_afficher(tr("HEROS_NOM_AFFICHE"), tr(Enquete.definition(id)["citation"]), "")
	_vider_boutons()
	_ajouter_bouton(tr("DLG_CONTINUER"), _resoudre.bind(id))


func _resoudre(id: String) -> void:
	var contredire: Dictionary = _noeud()["contredire"]
	# « bons » : plusieurs souvenirs peuvent faire craquer le personnage,
	# chacun menant à sa propre réaction.
	var bons: Dictionary = contredire.get("bons", {})
	if bons.has(id):
		_aller(bons[id])
		return
	# Mauvais souvenir : la méfiance monte.
	var niveau := _niveau_mefiance() + 1
	EtatJeu.ecrire(_cle("mefiance"), niveau)
	if niveau >= int(_donnees["mefiance_max"]):
		EtatJeu.ecrire(_cle("ferme"), true)
		_aller(_donnees["ferme"])
		return
	var reactions: Array = _donnees["reactions_echec"]
	_afficher(tr(_donnees["nom"]), tr(reactions[(niveau - 1) % reactions.size()]), "")
	_vider_boutons()
	_ajouter_bouton(tr("DLG_CONTINUER"), _aller.bind(_id_noeud))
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
	elif Enquete.est_connu(_souvenir_de_la_ligne):
		_invite_memoire.text = tr("DLG_PHRASE_MEMORISEE")
	else:
		_invite_memoire.text = tr("DLG_MEMORISER_PHRASE")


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
	_panneau.offset_top = -330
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

	_texte = Label.new()
	_texte.add_theme_font_size_override("font_size", 24)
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
