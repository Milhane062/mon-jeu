extends CharacterBody3D
## Garde qui fait sa ronde et surveille une zone interdite.
##
## - Il marche d'un point de ronde à l'autre (en ligne droite) et s'arrête
##   un moment à chaque point pour regarder autour de lui.
## - S'il voit le héros **dans la zone interdite**, sa jauge de soupçon
##   monte (plus vite de près). Hors de sa vue, elle redescend.
## - Jauge pleine : le héros est pris. Un dialogue s'ouvre (le héros donne
##   une excuse, la méfiance de la garnison monte), puis le garde le
##   reconduit à la sortie de la zone.
##
## Vision : un cône devant lui, bloqué par les obstacles. Il voit moins loin
## la nuit, et un héros accroupi se repère moins vite.

## Points de ronde, en coordonnées du monde.
@export var points_ronde: PackedVector3Array = []
## Zone que ce garde surveille.
@export var zone: Area3D
## Dialogue joué quand il prend le héros.
@export_file("*.json") var dialogue_pris: String = ""
@export var vitesse: float = 1.8
## Temps d'arrêt à chaque point de ronde, en secondes.
@export var pause_aux_points: float = 2.5
## Demi-angle du champ de vision, en degrés.
@export var demi_angle_vision: float = 55.0
## Distance de vue selon le moment de la journée, en mètres.
@export var portee_jour: float = 14.0
@export var portee_soir: float = 10.0
@export var portee_nuit: float = 6.0
## Temps pour que la jauge se remplisse quand le héros est tout près, en secondes.
@export var temps_detection: float = 1.5
## Méfiance de la garnison à partir de laquelle la couverture est grillée.
@export var mefiance_max: int = 4

const VITESSE_BAISSE := 0.35
const HAUTEUR_YEUX := 1.6

@onready var _jauge: Label3D = $Jauge
@onready var _modele: Node3D = $Modele

var soupcon := 0.0
var _index_point := 0
var _attente := 0.0
var _a_pris := false


func _physics_process(delta: float) -> void:
	var joueur := get_tree().get_first_node_in_group("joueur") as Node3D
	var voit: bool = joueur != null and zone != null and zone.joueur_dedans and _voit(joueur)

	if voit:
		# Plus le héros est près, plus le soupçon monte vite.
		var distance := global_position.distance_to(joueur.global_position)
		var proximite := clampf(1.0 - distance / _portee(), 0.2, 1.0)
		var facteur: float = 0.6 if joueur.est_accroupi() else 1.0
		soupcon += delta / temps_detection * proximite * facteur
		_regarder_vers(joueur.global_position, delta)
	else:
		soupcon -= delta * VITESSE_BAISSE
		_faire_la_ronde(delta)
	soupcon = clampf(soupcon, 0.0, 1.0)
	_maj_jauge()

	if soupcon >= 1.0 and not _a_pris:
		_prendre(joueur)


func _faire_la_ronde(delta: float) -> void:
	if points_ronde.is_empty():
		return
	if _attente > 0.0:
		_attente -= delta
		velocity = Vector3.ZERO
		# Pendant la pause, il balaie lentement du regard.
		_modele.rotate_y(sin(_attente * 1.5) * delta * 0.8)
		return
	var cible := points_ronde[_index_point]
	var vers := cible - global_position
	vers.y = 0.0
	if vers.length() < 0.2:
		_index_point = (_index_point + 1) % points_ronde.size()
		_attente = pause_aux_points
		velocity = Vector3.ZERO
		return
	velocity = vers.normalized() * vitesse
	move_and_slide()
	_regarder_vers(cible, delta)


func _regarder_vers(point: Vector3, delta: float) -> void:
	var vers := point - global_position
	vers.y = 0.0
	if vers.length() < 0.01:
		return
	var angle_cible := atan2(-vers.x, -vers.z)
	_modele.rotation.y = lerp_angle(_modele.rotation.y, angle_cible, clampf(6.0 * delta, 0.0, 1.0))


func _portee() -> float:
	match EtatJeu.moment:
		"soir": return portee_soir
		"nuit": return portee_nuit
	return portee_jour


## Le héros est-il dans son champ de vision, à portée, sans obstacle ?
func _voit(joueur: Node3D) -> bool:
	var yeux := global_position + Vector3.UP * HAUTEUR_YEUX
	var tete: Vector3 = joueur.position_tete()
	if yeux.distance_to(tete) > _portee():
		return false
	var devant := -_modele.global_transform.basis.z
	var vers := tete - yeux
	var vers_plat := Vector3(vers.x, 0, vers.z).normalized()
	if rad_to_deg(Vector3(devant.x, 0, devant.z).normalized().angle_to(vers_plat)) > demi_angle_vision:
		return false
	var requete := PhysicsRayQueryParameters3D.create(yeux, tete)
	requete.exclude = [get_rid(), joueur.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(requete).is_empty()


func _maj_jauge() -> void:
	_jauge.visible = soupcon > 0.01
	_jauge.text = "!" if soupcon >= 1.0 else "?"
	# Du blanc à l'orange puis au rouge, et le symbole grossit.
	_jauge.modulate = Color(1, 1, 1).lerp(Color(1, 0.55, 0.1), soupcon) if soupcon < 0.7 \
			else Color(1, 0.55, 0.1).lerp(Color(0.95, 0.15, 0.1), (soupcon - 0.7) / 0.3)
	_jauge.font_size = int(lerpf(60, 110, soupcon))


## Le héros est pris : dialogue d'excuse, puis retour à la sortie de la zone.
func _prendre(joueur: Node3D) -> void:
	_a_pris = true
	velocity = Vector3.ZERO
	BoiteDialogue.dialogue_termine.connect(_apres_dialogue.bind(joueur), CONNECT_ONE_SHOT)
	BoiteDialogue.ouvrir(dialogue_pris)


func _apres_dialogue(_id: String, joueur: Node3D) -> void:
	if int(EtatJeu.lire("mefiance_garnison", 0)) >= mefiance_max:
		EtatJeu.ecrire("couverture_grillee", true)
	joueur.global_position = zone.sortie.global_position
	soupcon = 0.0
	_a_pris = false
