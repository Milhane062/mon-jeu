extends Control
## Le mur : les souvenirs **marqués** par le joueur (F), épinglés sur un panneau de liège.
## Pour l'instant, c'est un simple tableau visuel : on peut déplacer les
## fiches à la souris pour s'organiser. Le jeu ne juge rien ici.

const TAILLE_FICHE := Vector2(210, 0)
## Espace réservé à chaque fiche lors du placement automatique.
const ECART := Vector2(240, 160)
## Nombre de fiches par ligne.
const COLONNES := 6
const COULEUR_LIEGE := Color(0.36, 0.26, 0.18)
const COULEUR_PAPIER := Color(0.92, 0.87, 0.74)

## Fiches affichées (identifiant -> PanelContainer).
var _fiches: Dictionary = {}
var _fiche_tenue: String = ""


func _ready() -> void:
	clip_contents = true


## Reconstruit toutes les fiches à partir de la mémoire du héros.
func rafraichir() -> void:
	for fiche in _fiches.values():
		fiche.queue_free()
	_fiches.clear()
	for id in Enquete.marques:
		if not Enquete.positions_mur.has(id):
			var rang := Enquete.positions_mur.size()
			Enquete.positions_mur[id] = Vector2(30 + (rang % COLONNES) * ECART.x, 30 + (rang / COLONNES) * ECART.y)
		_creer_fiche(id)
	queue_redraw()


func _creer_fiche(id: String) -> void:
	var def := Enquete.definition(id)
	var fiche := PanelContainer.new()
	fiche.custom_minimum_size = TAILLE_FICHE
	fiche.position = Enquete.positions_mur[id]

	var style := StyleBoxFlat.new()
	style.bg_color = COULEUR_PAPIER
	style.set_content_margin_all(12)
	style.set_corner_radius_all(3)
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 6
	fiche.add_theme_stylebox_override("panel", style)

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


func _sur_entree_fiche(event: InputEvent, id: String) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_fiche_tenue = id if event.pressed else ""
	elif event is InputEventMouseMotion and _fiche_tenue == id:
		var fiche: Control = _fiches[id]
		fiche.position += event.relative
		Enquete.positions_mur[id] = fiche.position
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), COULEUR_LIEGE)
	if _fiches.is_empty():
		draw_string(get_theme_default_font(), Vector2(40, 60), tr("CARNET_MUR_VIDE"),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 22, COULEUR_PAPIER)
	# Punaises en haut de chaque fiche.
	for fiche in _fiches.values():
		draw_circle(fiche.position + Vector2(fiche.size.x / 2.0, 4), 6, Color(0.6, 0.08, 0.08))
