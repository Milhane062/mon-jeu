extends CanvasLayer
## Le carnet (touche Tab) : la mémoire du héros.
##
## Deux onglets :
## - « Souvenirs » : tout ce que le héros a retenu, rangé par personne, par
##   lieu ou par sujet, ou seulement ce que le joueur a marqué (F) ;
## - « Mur » : les souvenirs marqués, épinglés, à organiser librement.
## Le jeu est mis en pause quand le carnet est ouvert.
## Une petite notification apparaît en haut de l'écran quand il retient quelque chose.
##
## L'interface est construite par le code (prototype, habillage plus tard).

const MurIndices := preload("res://systemes/enquete/mur_indices.gd")

var _fenetre: Control
var _onglets: TabContainer
var _liste: Tree
var _boutons_tri: Dictionary = {}
## Rangement choisi : "PERSONNES", "LIEUX", "SUJETS" ou "MARQUES".
var _tri := "PERSONNES"
var _selection := ""
var _detail_etiquettes: Label
var _bouton_marque: Button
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
	Enquete.retenu.connect(_sur_retenu)


## Carnet ouvert : on capte Tab et F ici, avant que les boutons ne s'en servent.
func _input(event: InputEvent) -> void:
	if not _fenetre.visible:
		return
	if event.is_action_pressed("carnet") or event.is_action_pressed("ui_cancel"):
		_basculer()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("memoriser"):
		if _onglets.current_tab == 0:
			_basculer_marque()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	# Pas de carnet pendant un dialogue.
	if BoiteDialogue.est_actif() or LecteurDocument.est_actif():
		return
	if event.is_action_pressed("carnet"):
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


## Refait la liste des souvenirs selon le rangement choisi. Un souvenir qui
## concerne deux personnes apparaît sous les deux.
func _rafraichir() -> void:
	for tri in _boutons_tri:
		_boutons_tri[tri].button_pressed = tri == _tri
	_liste.clear()
	var racine := _liste.create_item()
	var dossiers: Dictionary = {}
	var a_montrer := Enquete.marques if _tri == "MARQUES" else Enquete.connus
	for id in a_montrer:
		if _tri == "MARQUES":
			_ajouter_ligne(racine, id)
			continue
		for cle in _cles_rangement(Enquete.definition(id)):
			if not dossiers.has(cle):
				var dossier := _liste.create_item(racine)
				dossier.set_text(0, tr(cle))
				dossier.set_selectable(0, false)
				dossier.set_custom_color(0, Color(0.72, 0.58, 0.23))
				dossiers[cle] = dossier
			_ajouter_ligne(dossiers[cle], id)
	if not _selection in a_montrer:
		_selection = a_montrer.back() if not a_montrer.is_empty() else ""
	_afficher_detail(_selection)
	_mur.rafraichir()


func _ajouter_ligne(parent: TreeItem, id: String) -> void:
	var ligne := _liste.create_item(parent)
	ligne.set_text(0, tr(Enquete.definition(id)["titre"]))
	ligne.set_metadata(0, id)
	if Enquete.est_marque(id):
		ligne.set_custom_color(0, Color(0.6, 0.75, 0.95))


## Clés de texte des dossiers où ranger un souvenir, selon le tri choisi.
func _cles_rangement(def: Dictionary) -> Array:
	match _tri:
		"PERSONNES":
			return _cles("PERS_", def.get("personnes", []))
		"LIEUX":
			return _cles("LIEU_", [def["lieu"]] if def.get("lieu", "") != "" else [])
		_:
			return _cles("SUJET_", def.get("sujets", []))


func _cles(prefixe: String, noms: Array) -> Array:
	if noms.is_empty():
		return ["SUJET_DIVERS"]
	return noms.map(func(nom): return prefixe + nom.to_upper())


func _changer_tri(tri: String) -> void:
	_tri = tri
	_rafraichir()


func _sur_selection() -> void:
	_afficher_detail(_liste.get_selected().get_metadata(0))


func _basculer_marque() -> void:
	if _selection != "":
		Enquete.basculer_marque(_selection)
		_rafraichir()


func _afficher_detail(id: String) -> void:
	_selection = id
	_bouton_marque.visible = id != ""
	if id == "":
		_detail_type.text = ""
		_detail_titre.text = tr("CARNET_VIDE")
		_detail_texte.text = ""
		_detail_etiquettes.text = ""
		return
	var def := Enquete.definition(id)
	_detail_type.text = tr("TYPE_" + def["type"].to_upper())
	_detail_titre.text = tr(def["titre"])
	_detail_texte.text = tr(def["texte"])
	var etiquettes: Array = def.get("personnes", []).map(func(n): return tr("PERS_" + n.to_upper()))
	if def.get("lieu", "") != "":
		etiquettes.append(tr("LIEU_" + def["lieu"].to_upper()))
	etiquettes.append_array(def.get("sujets", []).map(func(n): return tr("SUJET_" + n.to_upper())))
	_detail_etiquettes.text = "  ·  ".join(etiquettes)
	_bouton_marque.text = tr("CARNET_RETIRER_MARQUE") if Enquete.est_marque(id) else tr("CARNET_MARQUER")


func _sur_retenu(etiquette: String) -> void:
	_notification.text = tr("CARNET_RETENU") % etiquette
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

	var gauche := VBoxContainer.new()
	gauche.custom_minimum_size = Vector2(800, 0)
	gauche.add_theme_constant_override("separation", 10)
	souvenirs.add_child(gauche)
	var rangee_tri := HBoxContainer.new()
	rangee_tri.add_theme_constant_override("separation", 8)
	gauche.add_child(rangee_tri)
	for tri in ["PERSONNES", "LIEUX", "SUJETS", "MARQUES"]:
		var bouton := Button.new()
		bouton.text = tr("CARNET_MARQUES" if tri == "MARQUES" else "CARNET_PAR_" + tri)
		bouton.toggle_mode = true
		bouton.focus_mode = Control.FOCUS_NONE
		bouton.add_theme_font_size_override("font_size", 18)
		bouton.pressed.connect(_changer_tri.bind(tri))
		rangee_tri.add_child(bouton)
		_boutons_tri[tri] = bouton
	_liste = Tree.new()
	_liste.hide_root = true
	_liste.allow_search = false  # sinon les lettres tapées font défiler la liste
	_liste.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_liste.add_theme_font_size_override("font_size", 18)
	_liste.item_selected.connect(_sur_selection)
	gauche.add_child(_liste)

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
	_detail_etiquettes = Label.new()
	_detail_etiquettes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_etiquettes.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	detail.add_child(_detail_etiquettes)
	_bouton_marque = Button.new()
	_bouton_marque.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_bouton_marque.focus_mode = Control.FOCUS_NONE
	_bouton_marque.add_theme_font_size_override("font_size", 18)
	_bouton_marque.pressed.connect(_basculer_marque)
	detail.add_child(_bouton_marque)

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
