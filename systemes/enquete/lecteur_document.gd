extends CanvasLayer
## Lecteur de documents (autoload `LecteurDocument`) : affiche un document
## en grand (registre, lettre, ordre…) ligne par ligne.
##
## Le héros retient tout ce qu'il lit, ligne après ligne, en deux ou trois
## secondes (les lignes pas encore lues sont pâles). Rien ne signale les
## lignes importantes. F marque la ligne sous la souris.
##
## Format du fichier (donnees/documents/*.json) :
##   { "id": "...", "titre": "CLE", "personnes": [], "lieu": "...",
##     "lignes": [ { "texte": "CLE", "id"?: "...", "sujets": [], "personnes"?: [] } ] }
## Une ligne avec "id" a un identifiant de souvenir fixe (pour qu'un dialogue
## puisse s'en servir dans ses « passages ») ; sinon il vaut "<document>:<numéro>".
## Chaque ligne lue devient un souvenir de type « document ».

signal document_ferme(id: String)

## Temps que met le héros à lire et retenir une ligne, en secondes.
const DUREE_LIGNE := 0.25
const COULEUR_ENCRE := Color(0.18, 0.13, 0.08)
const COULEUR_PAS_LU := Color(0.18, 0.13, 0.08, 0.35)

var _actif := false
var _donnees: Dictionary = {}
var _ligne_survolee := -1
var _ids_lignes: Array[String] = []
var _chrono := 0.0
var _a_retenu := false

var _fond: ColorRect
var _titre: Label
var _liste: VBoxContainer
var _progression: Label
var _cadres: Array[PanelContainer] = []
var _marques: Array[Label] = []
var _textes: Array[Label] = []
var _style_normal := StyleBoxFlat.new()
var _style_survol := StyleBoxFlat.new()


func _ready() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	_construire_interface()
	_fond.visible = false


func est_actif() -> bool:
	return _actif


## Ouvre le document décrit par ce fichier JSON.
## Avec mettre_en_pause = false (lecture dans une zone interdite), le monde
## continue de tourner pendant qu'on lit : un garde peut arriver.
func ouvrir(chemin: String, mettre_en_pause := true) -> void:
	var donnees = JSON.parse_string(FileAccess.get_file_as_string(chemin))
	if typeof(donnees) != TYPE_DICTIONARY:
		push_error("Document illisible : %s" % chemin)
		return
	ouvrir_page(donnees, mettre_en_pause)


## Ouvre une page déjà en mémoire (ex. une affiche examinée dans le décor).
func ouvrir_page(donnees: Dictionary, mettre_en_pause := true) -> void:
	_donnees = donnees
	_actif = true
	_chrono = 0.0
	_a_retenu = false
	_ligne_survolee = -1
	_titre.text = tr(_donnees["titre"])
	_remplir()
	_fond.visible = true
	# Fond moins sombre quand le monde continue : on voit venir le garde.
	_fond.color = Color(0, 0, 0, 0.6 if mettre_en_pause else 0.15)
	get_tree().paused = mettre_en_pause
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func fermer() -> void:
	_actif = false
	_fond.visible = false
	_ligne_survolee = -1
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if _a_retenu:
		Enquete.annoncer(tr(_donnees["titre"]))
	document_ferme.emit(_donnees.get("id", ""))


## La lecture avance : une ligne retenue tous les DUREE_LIGNE.
func _process(delta: float) -> void:
	if not _actif:
		return
	_chrono += delta
	while _chrono >= DUREE_LIGNE:
		_chrono -= DUREE_LIGNE
		var suivante := _premiere_ligne_non_lue()
		if suivante < 0:
			return
		Enquete.retenir(_ids_lignes[suivante])
		_a_retenu = true
		_maj_lignes()


func _premiere_ligne_non_lue() -> int:
	for i in _ids_lignes.size():
		if not Enquete.est_connu(_ids_lignes[i]):
			return i
	return -1


func _unhandled_input(event: InputEvent) -> void:
	if not _actif:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("interagir"):
		fermer()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("memoriser"):
		if _ligne_survolee >= 0:
			Enquete.basculer_marque(_ids_lignes[_ligne_survolee])
			_maj_lignes()
		get_viewport().set_input_as_handled()


## Crée une ligne cliquable par ligne du document, et déclare les souvenirs.
func _remplir() -> void:
	for enfant in _liste.get_children():
		enfant.queue_free()
	_cadres.clear()
	_marques.clear()
	_textes.clear()
	_ids_lignes.clear()
	var titre_doc := tr(_donnees["titre"])
	var lignes: Array = _donnees["lignes"]
	for i in lignes.size():
		var texte := tr(lignes[i]["texte"])
		var id_souvenir: String = lignes[i].get("id", "%s:%d" % [_donnees["id"], i + 1])
		_ids_lignes.append(id_souvenir)
		# Même présentation pour toutes les lignes : rien ne trahit l'importante.
		Enquete.definir_souvenir(id_souvenir, {
			"id": id_souvenir, "type": "document",
			"titre": Enquete.titre_automatique(titre_doc, texte),
			"texte": texte,
			"citation": tr("DOC_CITATION") % [titre_doc.to_lower(), texte],
			"personnes": lignes[i].get("personnes", _donnees.get("personnes", [])),
			"lieu": _donnees.get("lieu", ""),
			"sujets": lignes[i].get("sujets", ["divers"]),
		})
		var cadre := PanelContainer.new()
		cadre.add_theme_stylebox_override("panel", _style_normal)
		cadre.mouse_filter = Control.MOUSE_FILTER_STOP
		cadre.mouse_entered.connect(_survoler.bind(i))
		cadre.mouse_exited.connect(_quitter.bind(i))
		var rangee := HBoxContainer.new()
		rangee.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cadre.add_child(rangee)
		var etiquette := Label.new()
		etiquette.text = texte
		etiquette.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE
		etiquette.add_theme_font_size_override("font_size", 22)
		rangee.add_child(etiquette)
		var marque := Label.new()
		marque.mouse_filter = Control.MOUSE_FILTER_IGNORE
		marque.add_theme_font_size_override("font_size", 16)
		marque.add_theme_color_override("font_color", Color(0.2, 0.32, 0.55))
		rangee.add_child(marque)
		_liste.add_child(cadre)
		_cadres.append(cadre)
		_marques.append(marque)
		_textes.append(etiquette)
	_maj_lignes()


func _survoler(i: int) -> void:
	_ligne_survolee = i
	_cadres[i].add_theme_stylebox_override("panel", _style_survol)
	_maj_lignes()


func _quitter(i: int) -> void:
	if _ligne_survolee == i:
		_ligne_survolee = -1
	_cadres[i].add_theme_stylebox_override("panel", _style_normal)
	_maj_lignes()


## Lignes lues en encre foncée, marques du joueur, et avancée de la lecture.
func _maj_lignes() -> void:
	var lues := 0
	for i in _marques.size():
		var lue := Enquete.est_connu(_ids_lignes[i])
		lues += int(lue)
		_textes[i].add_theme_color_override("font_color", COULEUR_ENCRE if lue else COULEUR_PAS_LU)
		if Enquete.est_marque(_ids_lignes[i]):
			_marques[i].text = tr("INVITE_MARQUE")
		elif lue and i == _ligne_survolee:
			_marques[i].text = tr("INVITE_MARQUER")
		else:
			_marques[i].text = ""
	_progression.text = tr("DOC_RETENU") if lues == _marques.size() \
			else tr("DOC_LECTURE") % [lues, _marques.size()]


func _construire_interface() -> void:
	_style_normal.bg_color = Color(0, 0, 0, 0)
	_style_normal.set_content_margin_all(6)
	_style_survol.bg_color = Color(0.55, 0.42, 0.2, 0.18)
	_style_survol.set_content_margin_all(6)
	_style_survol.set_corner_radius_all(3)

	# Fond sombre sur tout l'écran.
	_fond = ColorRect.new()
	_fond.color = Color(0, 0, 0, 0.6)
	_fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fond)

	# La page (couleur parchemin), centrée.
	var page := PanelContainer.new()
	page.set_anchors_preset(Control.PRESET_CENTER)
	page.custom_minimum_size = Vector2(900, 0)
	page.grow_horizontal = Control.GROW_DIRECTION_BOTH
	page.grow_vertical = Control.GROW_DIRECTION_BOTH
	var style_page := StyleBoxFlat.new()
	style_page.bg_color = Color(0.9, 0.84, 0.68)
	style_page.border_color = Color(0.45, 0.33, 0.18)
	style_page.set_border_width_all(3)
	style_page.set_content_margin_all(40)
	page.add_theme_stylebox_override("panel", style_page)
	_fond.add_child(page)

	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 14)
	page.add_child(colonne)
	_titre = Label.new()
	_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titre.add_theme_font_size_override("font_size", 30)
	_titre.add_theme_color_override("font_color", Color(0.3, 0.17, 0.08))
	colonne.add_child(_titre)
	colonne.add_child(HSeparator.new())
	_liste = VBoxContainer.new()
	_liste.add_theme_constant_override("separation", 2)
	colonne.add_child(_liste)
	colonne.add_child(HSeparator.new())
	_progression = Label.new()
	_progression.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progression.add_theme_font_size_override("font_size", 18)
	_progression.add_theme_color_override("font_color", Color(0.2, 0.32, 0.55))
	colonne.add_child(_progression)
	var aide := Label.new()
	aide.text = tr("DOC_AIDE")
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aide.add_theme_font_size_override("font_size", 16)
	aide.add_theme_color_override("font_color", Color(0.35, 0.28, 0.2))
	colonne.add_child(aide)
