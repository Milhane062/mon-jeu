extends Control
## Le mur d'indices : des fiches épinglées sur un panneau, reliées par des
## fils rouges quand le joueur a trouvé une déduction.
##
## - Glisser une fiche : la déplacer.
## - Cliquer sur deux fiches : tenter de les relier.

## Demande au carnet de tenter une liaison entre deux fiches.
signal liaison_demandee(a: String, b: String)

const TAILLE_FICHE := Vector2(210, 0)
## Espace réservé à chaque fiche lors du placement automatique.
const ECART := Vector2(240, 160)
## Nombre de fiches par ligne pour les éléments.
const COLONNES := 6
const COULEUR_LIEGE := Color(0.36, 0.26, 0.18)
const COULEUR_FIL := Color(0.75, 0.1, 0.1)
const COULEUR_PAPIER := Color(0.92, 0.87, 0.74)
const COULEUR_DEDUCTION := Color(0.86, 0.72, 0.52)
const COULEUR_SELECTION := Color(1.0, 0.82, 0.2)

## Fiches affichées (identifiant -> PanelContainer).
var _fiches: Dictionary = {}
## Fiche sélectionnée en attente d'une deuxième (vide si aucune).
var _selection: String = ""

# État du glisser-déposer.
var _fiche_tenue: String = ""
var _depart_souris := Vector2.ZERO
var _a_bouge := false


func _ready() -> void:
	clip_contents = true


## Reconstruit toutes les fiches à partir de l'état de l'enquête.
func rafraichir() -> void:
	for fiche in _fiches.values():
		fiche.queue_free()
	_fiches.clear()

	var rang := 0
	for id in Enquete.connus:
		if not Enquete.positions_mur.has(id):
			Enquete.positions_mur[id] = _position_initiale(id, rang)
		_creer_fiche(id)
		if not Enquete.est_deduction(id):
			rang += 1
	queue_redraw()


func _position_initiale(id: String, rang: int) -> Vector2:
	var parents := Enquete.parents_de(id)
	var position: Vector2
	if parents.is_empty():
		# Éléments : rangés en grille en haut du mur.
		position = Vector2(30 + (rang % COLONNES) * ECART.x, 30 + (rang / COLONNES) * ECART.y)
	else:
		# Déduction : centrée sous ses deux éléments d'origine.
		var a: Vector2 = Enquete.positions_mur.get(parents[0], Vector2.ZERO)
		var b: Vector2 = Enquete.positions_mur.get(parents[1], Vector2.ZERO)
		position = Vector2((a.x + b.x) / 2.0, maxf(a.y, b.y) + ECART.y)
	# On décale vers la droite tant que la place est déjà prise.
	while _place_occupee(position, id):
		position.x += ECART.x
	return position


## Vrai si une autre fiche se trouve déjà (à peu près) à cet endroit.
func _place_occupee(position: Vector2, id: String) -> bool:
	var zone := Rect2(position, ECART - Vector2(20, 20))
	for autre in Enquete.positions_mur:
		if autre != id and zone.intersects(Rect2(Enquete.positions_mur[autre], ECART - Vector2(20, 20))):
			return true
	return false


func _creer_fiche(id: String) -> void:
	var def := Enquete.definition(id)
	var fiche := PanelContainer.new()
	fiche.custom_minimum_size = TAILLE_FICHE
	fiche.position = Enquete.positions_mur[id]
	fiche.mouse_filter = Control.MOUSE_FILTER_STOP

	var texte := Label.new()
	texte.text = "%s\n%s" % [tr("TYPE_" + def["type"].to_upper()), tr(def["titre"])]
	texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texte.add_theme_color_override("font_color", Color(0.12, 0.1, 0.08))
	texte.add_theme_font_size_override("font_size", 18)
	texte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fiche.add_child(texte)

	fiche.gui_input.connect(_sur_entree_fiche.bind(id))
	add_child(fiche)
	_fiches[id] = fiche
	_appliquer_style(id)


func _appliquer_style(id: String) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = COULEUR_DEDUCTION if Enquete.est_deduction(id) else COULEUR_PAPIER
	style.set_content_margin_all(12)
	style.set_corner_radius_all(3)
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 6
	if id == _selection:
		style.set_border_width_all(4)
		style.border_color = COULEUR_SELECTION
	_fiches[id].add_theme_stylebox_override("panel", style)


func _sur_entree_fiche(event: InputEvent, id: String) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_fiche_tenue = id
			_depart_souris = event.global_position
			_a_bouge = false
		else:
			if not _a_bouge:
				_cliquer(id)
			_fiche_tenue = ""
	elif event is InputEventMouseMotion and _fiche_tenue == id:
		if event.global_position.distance_to(_depart_souris) > 6.0:
			_a_bouge = true
		if _a_bouge:
			var fiche: Control = _fiches[id]
			fiche.position += event.relative
			Enquete.positions_mur[id] = fiche.position
			queue_redraw()


func _cliquer(id: String) -> void:
	if _selection == "":
		_selection = id
		_appliquer_style(id)
	elif _selection == id:
		_selection = ""
		_appliquer_style(id)
	else:
		var premiere := _selection
		_selection = ""
		if _fiches.has(premiere):
			_appliquer_style(premiere)
		liaison_demandee.emit(premiere, id)


func _centre(id: String) -> Vector2:
	var fiche: Control = _fiches[id]
	return fiche.position + fiche.size / 2.0


func _draw() -> void:
	# Fond de liège.
	draw_rect(Rect2(Vector2.ZERO, size), COULEUR_LIEGE)
	# Fils rouges : de chaque élément d'origine vers sa déduction.
	for id in _fiches:
		for parent in Enquete.parents_de(id):
			if _fiches.has(parent):
				draw_line(_centre(parent), _centre(id), COULEUR_FIL, 3.0, true)
	# Punaises en haut de chaque fiche.
	for id in _fiches:
		var fiche: Control = _fiches[id]
		draw_circle(fiche.position + Vector2(fiche.size.x / 2.0, 4), 6, Color(0.6, 0.08, 0.08))
