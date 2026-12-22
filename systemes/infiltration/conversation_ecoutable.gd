extends Node3D
## Une conversation entre deux personnages, que le héros peut écouter en
## cachette.
##
## - De loin : une bulle « … » flotte au-dessus d'eux (ils parlent, mais on
##   n'entend rien).
## - Dans la zone d'écoute, **sans être vu** : les répliques s'affichent
##   au-dessus de celui qui parle. Une réplique importante peut être
##   mémorisée avec F.
## - **Repéré** (trop près, ou visible dans leur champ de vision) : ils se
##   taisent et réagissent. Ils reprennent un peu plus tard, une fois le
##   héros parti.
##
## « Vu » = l'un des deux regarde à peu près dans la direction du héros
## (cône de vision) ET rien ne bloque la ligne entre ses yeux et la tête du
## héros. Accroupi derrière une barrière basse, la tête du héros est cachée.

## Fichier JSON de la conversation (répliques, réaction si repéré).
@export_file("*.json") var fichier: String = ""
## Rayon dans lequel on entend la conversation, en mètres.
@export var rayon_ecoute: float = 7.0
## En dessous de cette distance, on est forcément repéré.
@export var distance_trop_pres: float = 2.5
## Demi-angle du champ de vision des personnages, en degrés.
@export var demi_angle_vision: float = 60.0
## Durée d'affichage de chaque réplique, en secondes.
@export var duree_replique: float = 4.0
## Pause avant que la conversation ne reprenne depuis le début.
@export var pause_avant_reprise: float = 12.0

@onready var _personnages: Array[Node3D] = [$Personnage1, $Personnage2]
@onready var _bulle: Label3D = $Bulle
@onready var _repliques: Array[Label3D] = [$Personnage1/Replique, $Personnage2/Replique]

enum Etat { PARLE, PAUSE }

var _donnees: Dictionary = {}
var _etat := Etat.PARLE
var _index := 0
var _chrono := 0.0
var _souvenir_affiche := ""


func _ready() -> void:
	_donnees = JSON.parse_string(FileAccess.get_file_as_string(fichier))
	# Les deux personnages se font face.
	_personnages[0].look_at(_personnages[1].global_position, Vector3.UP)
	_personnages[1].look_at(_personnages[0].global_position, Vector3.UP)
	_effacer_repliques()


func _process(delta: float) -> void:
	var joueur := _trouver_joueur()
	_chrono += delta

	if _etat == Etat.PAUSE:
		_bulle.visible = false
		if _chrono >= pause_avant_reprise and (joueur == null or not _dans_zone(joueur)):
			_etat = Etat.PARLE
			_index = 0
			_chrono = 0.0
			_effacer_repliques()
		return

	# Ils parlent : on avance dans les répliques (que le héros écoute ou non).
	if _chrono >= duree_replique:
		_chrono = 0.0
		_index += 1
		if _index >= _donnees["repliques"].size():
			_passer_en_pause()
			return

	var ecoute := joueur != null and _dans_zone(joueur)
	if ecoute and _est_repere(joueur):
		_reagir()
		return

	_bulle.visible = not ecoute
	_effacer_repliques()
	if ecoute:
		var replique: Dictionary = _donnees["repliques"][_index]
		var etiquette := _repliques[int(replique["qui"])]
		etiquette.text = tr(replique["texte"])
		_souvenir_affiche = replique.get("memorisable", "")
		if _souvenir_affiche != "":
			var invite := tr("INVITE_MEMORISE") if Enquete.est_connu(_souvenir_affiche) else tr("INVITE_MEMORISER")
			etiquette.text += "\n" + invite


func _unhandled_input(event: InputEvent) -> void:
	if _souvenir_affiche != "" and event.is_action_pressed("memoriser"):
		Enquete.ajouter_souvenir(_souvenir_affiche)
		get_viewport().set_input_as_handled()


## Repéré : ils se taisent, l'un d'eux réagit, puis pause.
func _reagir() -> void:
	_effacer_repliques()
	_repliques[0].text = tr(_donnees["reaction_repere"])
	_passer_en_pause()


func _passer_en_pause() -> void:
	_etat = Etat.PAUSE
	_chrono = 0.0
	_souvenir_affiche = ""
	_bulle.visible = false


func _effacer_repliques() -> void:
	for etiquette in _repliques:
		etiquette.text = ""
	_souvenir_affiche = ""


func _trouver_joueur() -> Node3D:
	return get_tree().get_first_node_in_group("joueur")


func _dans_zone(joueur: Node3D) -> bool:
	return joueur.global_position.distance_to(global_position) <= rayon_ecoute


func _est_repere(joueur: Node3D) -> bool:
	var tete: Vector3 = joueur.position_tete()
	for personnage in _personnages:
		var yeux := personnage.global_position + Vector3.UP * 1.6
		if yeux.distance_to(tete) <= distance_trop_pres:
			return true
		# Le héros est-il dans son champ de vision ?
		var vers_joueur := (tete - yeux).normalized()
		var devant := -personnage.global_transform.basis.z
		if rad_to_deg(devant.angle_to(vers_joueur)) > demi_angle_vision:
			continue
		# Rien ne bloque la vue ? (on ignore les corps des deux personnages)
		var requete := PhysicsRayQueryParameters3D.create(yeux, tete)
		requete.exclude = [joueur.get_rid()] + _personnages.map(func(p): return p.get_rid())
		if get_world_3d().direct_space_state.intersect_ray(requete).is_empty():
			return true
	return false
