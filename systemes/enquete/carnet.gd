extends CanvasLayer
## Le carnet d'enquête (touche Tab).
##
## Deux onglets :
## - « Notes » : la liste des éléments, leur détail, et un bouton pour relier
##   les deux éléments sélectionnés ;
## - « Mur » : le mur d'indices (voir mur_indices.gd).
## Le jeu est mis en pause quand le carnet est ouvert.
##
## L'interface est construite par le code pour l'instant (prototype) ;
## elle passera dans une scène éditable quand on fera le vrai habillage.

const MurIndices := preload("res://systemes/enquete/mur_indices.gd")

var _fenetre: Control
var _onglets: TabContainer
var _liste: VBoxContainer
var _detail_type: Label
var _detail_titre: Label
var _detail_texte: Label
var _bouton_relier: Button
var _message: Label
var _mur: Control
var _notification: Label
var _tween_notification: Tween

## Boutons de la liste (identifiant -> Button) et sélection en cours (2 max).
var _boutons: Dictionary = {}
var _selection: Array[String] = []


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS  # fonctionne même jeu en pause
	_construire_interface()
	_fenetre.visible = false
	Enquete.element_ajoute.connect(_sur_element_ajoute)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("carnet"):
		_basculer()
		get_viewport().set_input_as_handled()
	elif _fenetre.visible and event.is_action_pressed("ui_cancel"):
		_basculer()
		get_viewport().set_input_as_handled()


func _basculer() -> void:
	_fenetre.visible = not _fenetre.visible
	get_tree().paused = _fenetre.visible
	if _fenetre.visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_message.text = ""
		_rafraichir()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# --- Construction de l'interface -------------------------------------------

func _construire_interface() -> void:
	# Notification en bas de l'écran (visible même carnet fermé).
	_notification = Label.new()
	_notification.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_notification.offset_top = -90
	_notification.offset_bottom = -50
	_notification.offset_left = -400
	_notification.offset_right = 400
	_notification.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notification.add_theme_font_size_override("font_size", 22)
	_notification.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_notification.modulate.a = 0.0
	add_child(_notification)

	# Fenêtre principale.
	_fenetre = PanelContainer.new()
	_fenetre.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fenetre.offset_left = 60
	_fenetre.offset_top = 40
	_fenetre.offset_right = -60
	_fenetre.offset_bottom = -40
	var fond := StyleBoxFlat.new()
	fond.bg_color = Color(0.13, 0.11, 0.1, 0.97)
	fond.set_content_margin_all(20)
	fond.set_corner_radius_all(6)
	_fenetre.add_theme_stylebox_override("panel", fond)
	add_child(_fenetre)

	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 10)
	_fenetre.add_child(colonne)

	var titre := Label.new()
	titre.text = tr("CARNET_TITRE")
	titre.add_theme_font_size_override("font_size", 30)
	titre.add_theme_color_override("font_color", Color(0.72, 0.58, 0.23))
	colonne.add_child(titre)

	_onglets = TabContainer.new()
	_onglets.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_onglets.add_theme_font_size_override("font_size", 20)
	colonne.add_child(_onglets)

	_construire_onglet_notes()

	_mur = MurIndices.new()
	_mur.name = tr("CARNET_ONGLET_MUR")
	_mur.liaison_demandee.connect(_tenter_liaison)
	_onglets.add_child(_mur)

	_message = Label.new()
	_message.add_theme_font_size_override("font_size", 22)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	colonne.add_child(_message)

	# Connecté seulement maintenant : tout l'onglet « Notes » doit déjà exister.
	_onglets.tab_changed.connect(func(_i): _rafraichir())

	var aide := Label.new()
	aide.text = tr("CARNET_AIDE")
	aide.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	colonne.add_child(aide)


func _construire_onglet_notes() -> void:
	var notes := HBoxContainer.new()
	notes.name = tr("CARNET_ONGLET_NOTES")
	notes.add_theme_constant_override("separation", 24)
	_onglets.add_child(notes)

	var defilement := ScrollContainer.new()
	defilement.custom_minimum_size = Vector2(380, 0)
	defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	notes.add_child(defilement)

	_liste = VBoxContainer.new()
	_liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defilement.add_child(_liste)

	var detail := VBoxContainer.new()
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation", 12)
	notes.add_child(detail)

	_detail_type = Label.new()
	_detail_type.add_theme_color_override("font_color", Color(0.72, 0.58, 0.23))
	detail.add_child(_detail_type)

	_detail_titre = Label.new()
	_detail_titre.add_theme_font_size_override("font_size", 26)
	_detail_titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_child(_detail_titre)

	_detail_texte = Label.new()
	_detail_texte.add_theme_font_size_override("font_size", 20)
	_detail_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_texte.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_child(_detail_texte)

	_bouton_relier = Button.new()
	_bouton_relier.text = tr("CARNET_RELIER")
	_bouton_relier.add_theme_font_size_override("font_size", 20)
	_bouton_relier.disabled = true
	_bouton_relier.pressed.connect(func(): _tenter_liaison(_selection[0], _selection[1]))
	detail.add_child(_bouton_relier)


# --- Mise à jour -------------------------------------------------------------

func _rafraichir() -> void:
	for bouton in _boutons.values():
		bouton.queue_free()
	_boutons.clear()
	_selection = _selection.filter(func(id): return id in Enquete.connus)

	for id in Enquete.connus:
		var def := Enquete.definition(id)
		var bouton := Button.new()
		bouton.toggle_mode = true
		bouton.button_pressed = id in _selection
		bouton.alignment = HORIZONTAL_ALIGNMENT_LEFT
		bouton.text = "%s  —  %s" % [tr("TYPE_" + def["type"].to_upper()), tr(def["titre"])]
		bouton.add_theme_font_size_override("font_size", 18)
		bouton.toggled.connect(_sur_bouton_bascule.bind(id))
		_liste.add_child(bouton)
		_boutons[id] = bouton

	if _selection.is_empty():
		_afficher_detail(Enquete.connus.back() if not Enquete.connus.is_empty() else "")
	else:
		_afficher_detail(_selection.back())
	_bouton_relier.disabled = _selection.size() != 2

	_mur.rafraichir()


func _sur_bouton_bascule(appuye: bool, id: String) -> void:
	if appuye:
		_selection.append(id)
		# Deux éléments au maximum : on retire le plus ancien.
		if _selection.size() > 2:
			var retire: String = _selection.pop_front()
			_boutons[retire].set_pressed_no_signal(false)
	else:
		_selection.erase(id)
	_afficher_detail(id)
	_bouton_relier.disabled = _selection.size() != 2


func _afficher_detail(id: String) -> void:
	if id == "":
		_detail_type.text = ""
		_detail_titre.text = tr("CARNET_VIDE")
		_detail_texte.text = ""
		return
	var def := Enquete.definition(id)
	_detail_type.text = tr("TYPE_" + def["type"].to_upper())
	_detail_titre.text = tr(def["titre"])
	_detail_texte.text = tr(def["texte"])


func _tenter_liaison(a: String, b: String) -> void:
	var reponse := Enquete.tenter_liaison(a, b)
	match reponse["resultat"]:
		Enquete.Resultat.NOUVELLE_DEDUCTION:
			_message.add_theme_color_override("font_color", Color(0.9, 0.75, 0.3))
			_message.text = tr("CARNET_DEDUCTION") % tr(Enquete.definition(reponse["id"])["titre"])
			_selection = [reponse["id"]]
		Enquete.Resultat.DEJA_TROUVEE:
			_message.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
			_message.text = tr("CARNET_DEJA_TROUVEE")
		_:
			_message.add_theme_color_override("font_color", Color(0.85, 0.4, 0.35))
			_message.text = tr("CARNET_NE_COLLE_PAS")
			_selection.clear()
	_rafraichir()


func _sur_element_ajoute(id: String) -> void:
	if Enquete.est_deduction(id):
		return
	_notification.text = tr("CARNET_NOUVEL_ELEMENT") % tr(Enquete.definition(id)["titre"])
	if _tween_notification:
		_tween_notification.kill()
	_tween_notification = create_tween()
	_notification.modulate.a = 1.0
	_tween_notification.tween_interval(2.5)
	_tween_notification.tween_property(_notification, "modulate:a", 0.0, 0.8)
