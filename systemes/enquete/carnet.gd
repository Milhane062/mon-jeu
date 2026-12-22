extends CanvasLayer
## Le carnet (touche Tab) : la mémoire du héros.
##
## Deux onglets :
## - « Souvenirs » : la liste des souvenirs fixés et leur détail ;
## - « Mur » : les mêmes souvenirs épinglés, à organiser librement.
## Le jeu est mis en pause quand le carnet est ouvert.
## Une petite notification apparaît en haut de l'écran à chaque nouveau souvenir.
##
## L'interface est construite par le code (prototype, habillage plus tard).

const MurIndices := preload("res://systemes/enquete/mur_indices.gd")

var _fenetre: Control
var _onglets: TabContainer
var _liste: VBoxContainer
var _detail_type: Label
var _detail_titre: Label
var _detail_texte: Label
var _mur: Control
var _notification: Label
var _tween_notification: Tween


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS  # fonctionne même jeu en pause
	_construire_interface()
	_fenetre.visible = false
	Enquete.souvenir_ajoute.connect(_sur_souvenir_ajoute)


func _unhandled_input(event: InputEvent) -> void:
	# Pas de carnet pendant un dialogue.
	if BoiteDialogue.est_actif() or LecteurDocument.est_actif():
		return
	if event.is_action_pressed("carnet") or (_fenetre.visible and event.is_action_pressed("ui_cancel")):
		_basculer()
		get_viewport().set_input_as_handled()


func _basculer() -> void:
	_fenetre.visible = not _fenetre.visible
	get_tree().paused = _fenetre.visible
	if _fenetre.visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_rafraichir()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _rafraichir() -> void:
	for enfant in _liste.get_children():
		enfant.queue_free()
	for id in Enquete.connus:
		var def := Enquete.definition(id)
		var bouton := Button.new()
		bouton.alignment = HORIZONTAL_ALIGNMENT_LEFT
		bouton.text = "%s  —  %s" % [tr("TYPE_" + def["type"].to_upper()), tr(def["titre"])]
		bouton.add_theme_font_size_override("font_size", 18)
		bouton.pressed.connect(_afficher_detail.bind(id))
		_liste.add_child(bouton)
	_afficher_detail(Enquete.connus.back() if not Enquete.connus.is_empty() else "")
	_mur.rafraichir()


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


func _sur_souvenir_ajoute(id: String) -> void:
	_notification.text = tr("CARNET_NOUVEAU_SOUVENIR") % tr(Enquete.definition(id)["titre"])
	if _tween_notification:
		_tween_notification.kill()
	_tween_notification = create_tween()
	_notification.modulate.a = 1.0
	_tween_notification.tween_interval(2.5)
	_tween_notification.tween_property(_notification, "modulate:a", 0.0, 0.8)


# --- Construction de l'interface -------------------------------------------

func _construire_interface() -> void:
	_notification = Label.new()
	_notification.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_notification.offset_top = 30
	_notification.offset_bottom = 70
	_notification.offset_left = -500
	_notification.offset_right = 500
	_notification.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notification.add_theme_font_size_override("font_size", 22)
	_notification.add_theme_color_override("font_color", Color(0.6, 0.75, 0.95))
	_notification.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_notification.modulate.a = 0.0
	add_child(_notification)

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

	# Onglet « Souvenirs ».
	var souvenirs := HBoxContainer.new()
	souvenirs.name = tr("CARNET_ONGLET_SOUVENIRS")
	souvenirs.add_theme_constant_override("separation", 24)
	_onglets.add_child(souvenirs)

	var defilement := ScrollContainer.new()
	defilement.custom_minimum_size = Vector2(420, 0)
	defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	souvenirs.add_child(defilement)
	_liste = VBoxContainer.new()
	_liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defilement.add_child(_liste)

	var detail := VBoxContainer.new()
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation", 12)
	souvenirs.add_child(detail)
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
	detail.add_child(_detail_texte)

	# Onglet « Mur ».
	_mur = MurIndices.new()
	_mur.name = tr("CARNET_ONGLET_MUR")
	_onglets.add_child(_mur)
	_onglets.tab_changed.connect(func(_i): _mur.rafraichir())

	var aide := Label.new()
	aide.text = tr("CARNET_AIDE")
	aide.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	colonne.add_child(aide)
