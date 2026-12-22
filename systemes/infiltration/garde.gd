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
## Comportement (trois états) :
## - RONDE : il marche d'un point à l'autre.
## - ALERTE : il t'a aperçu ; il s'arrête, se tourne vers toi et s'avance
##   vers l'endroit où il t'a vu.
## - RECHERCHE : il t'a perdu de vue ; il va jusqu'au dernier endroit où il
##   t'a vu, regarde autour de lui quelques secondes, puis reprend sa ronde.
##
## Ouïe : dans la zone, il **entend** le héros qui bouge près de lui, même
## dans son dos (de loin s'il court, de plus près s'il marche, presque pas
## s'il est accroupi ; rien s'il est immobile). Il se retourne alors.
## Imprévisible : pauses de durée variable, regards dans des directions au
## hasard, et il se retourne parfois en pleine ronde pour regarder derrière lui.
##
## Vision : un cône devant lui (affiché au sol pour l'instant, pour les
## tests), bloqué par les obstacles. Il voit bien moins loin la nuit, et un
## héros accroupi se repère moins vite.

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
@export var portee_jour: float = 12.0
@export var portee_soir: float = 8.0
@export var portee_nuit: float = 4.0
## Distance à laquelle il entend le héros, selon son allure, en mètres.
@export var ouie_course: float = 8.0
@export var ouie_marche: float = 4.0
@export var ouie_accroupi: float = 1.3
## Durée pendant laquelle il fouille du regard l'endroit où il t'a perdu.
@export var duree_recherche: float = 8.0
## Temps pour que la jauge se remplisse quand le héros est tout près, en secondes.
@export var temps_detection: float = 1.0
## Méfiance de la garnison à partir de laquelle la couverture est grillée.
@export var mefiance_max: int = 4

const VITESSE_BAISSE := 0.2
const HAUTEUR_YEUX := 1.6

enum Etat { RONDE, ALERTE, RECHERCHE }

@onready var _jauge: Label3D = $Jauge
@onready var _modele: Node3D = $Modele
@onready var _cone: MeshInstance3D = $Modele/ConeVision

var soupcon := 0.0
var etat := Etat.RONDE
var _index_point := 0
var _attente := 0.0
var _a_pris := false
var _derniere_position_vue := Vector3.ZERO
var _chrono_recherche := 0.0
var _temps_bloque := 0.0
var _angle_regard := 0.0
var _prochain_regard_arriere := 5.0
var _regard_arriere := 0.0
var _materiau_cone := StandardMaterial3D.new()


func _ready() -> void:
	_materiau_cone.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_materiau_cone.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_materiau_cone.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cone.material_override = _materiau_cone
	EtatJeu.moment_change.connect(func(_m): _construire_cone())
	_construire_cone()


func _physics_process(delta: float) -> void:
	var joueur := get_tree().get_first_node_in_group("joueur") as Node3D
	var dans_zone: bool = joueur != null and zone != null and zone.joueur_dedans
	var voit: bool = dans_zone and _voit(joueur)
	var entend: bool = dans_zone and not voit and _entend(joueur)

	if entend:
		# Un bruit dans son dos : il se retourne vivement et vient voir.
		soupcon += delta * 0.5
		_derniere_position_vue = joueur.global_position
		etat = Etat.ALERTE
		_regarder_vers(joueur.global_position, delta * 2.5)
	elif voit:
		# Plus le héros est près, plus le soupçon monte vite.
		var distance := global_position.distance_to(joueur.global_position)
		var proximite := clampf(1.0 - distance / _portee(), 0.35, 1.0)
		if distance < 3.0:
			proximite = 1.5
		var facteur: float = 0.6 if joueur.est_accroupi() else 1.0
		soupcon += delta / temps_detection * proximite * facteur
		_derniere_position_vue = joueur.global_position
		etat = Etat.ALERTE
		# Il s'arrête, te fixe, et s'avance lentement vers toi.
		_regarder_vers(joueur.global_position, delta)
		_marcher_vers(joueur.global_position, vitesse * 0.5, 1.5)
	else:
		soupcon -= delta * VITESSE_BAISSE
		match etat:
			Etat.ALERTE:
				# Il t'a perdu de vue : il va voir où tu étais.
				etat = Etat.RECHERCHE
				_chrono_recherche = duree_recherche
			Etat.RECHERCHE:
				_rechercher(delta)
			Etat.RONDE:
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
		# Pendant la pause, il regarde dans des directions au hasard.
		if randf() < delta * 0.7:
			_angle_regard = randf_range(-PI, PI)
		_modele.rotation.y = lerp_angle(_modele.rotation.y, _angle_regard, clampf(2.5 * delta, 0.0, 1.0))
		return
	# De temps en temps, il s'arrête et se retourne pour regarder derrière lui.
	if _regard_arriere > 0.0:
		_regard_arriere -= delta
		velocity = Vector3.ZERO
		_modele.rotation.y = lerp_angle(_modele.rotation.y, _angle_regard, clampf(4.0 * delta, 0.0, 1.0))
		return
	_prochain_regard_arriere -= delta
	if _prochain_regard_arriere <= 0.0:
		_prochain_regard_arriere = randf_range(4.0, 9.0)
		_regard_arriere = randf_range(1.2, 2.2)
		_angle_regard = _modele.rotation.y + PI
		return
	var cible := points_ronde[_index_point]
	var vers := cible - global_position
	vers.y = 0.0
	if vers.length() < 0.2:
		_index_point = (_index_point + 1) % points_ronde.size()
		_attente = pause_aux_points * randf_range(0.5, 1.6)
		_angle_regard = randf_range(-PI, PI)
		velocity = Vector3.ZERO
		return
	velocity = vers.normalized() * vitesse
	move_and_slide()
	_regarder_vers(cible, delta)
	# Bloqué par un obstacle ? Au bout d'un moment, il passe au point suivant.
	if get_real_velocity().length() < vitesse * 0.2:
		_temps_bloque += delta
		if _temps_bloque > 1.5:
			_index_point = (_index_point + 1) % points_ronde.size()
			_temps_bloque = 0.0
	else:
		_temps_bloque = 0.0


## Va jusqu'au dernier endroit où il t'a vu, puis regarde autour de lui.
func _rechercher(delta: float) -> void:
	_chrono_recherche -= delta
	var en_route := _marcher_vers(_derniere_position_vue, vitesse * 1.2, 0.6)
	if en_route and get_real_velocity().length() > 0.2:
		_regarder_vers(_derniere_position_vue, delta)
	else:
		# Arrivé (ou bloqué par un obstacle) : il tourne sur lui-même en cherchant.
		_modele.rotate_y(delta * 1.4)
	if _chrono_recherche <= 0.0:
		etat = Etat.RONDE
		soupcon = minf(soupcon, 0.3)


## Avance vers un point. Renvoie false une fois arrivé (à « marge » près).
func _marcher_vers(point: Vector3, vitesse_voulue: float, marge: float) -> bool:
	var vers := point - global_position
	vers.y = 0.0
	if vers.length() <= marge:
		velocity = Vector3.ZERO
		return false
	velocity = vers.normalized() * vitesse_voulue
	move_and_slide()
	return true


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


## L'entend-il bouger (même dans son dos) ?
func _entend(joueur: Node3D) -> bool:
	var vitesse_joueur := Vector3(joueur.velocity.x, 0, joueur.velocity.z).length()
	if vitesse_joueur < 0.5:
		return false
	var rayon := ouie_marche
	if joueur.est_accroupi():
		rayon = ouie_accroupi
	elif vitesse_joueur > 6.0:
		rayon = ouie_course
	return global_position.distance_to(joueur.global_position) <= rayon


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


## Dessine le champ de vision au sol : un éventail dont la longueur suit
## la portée du moment (jour, soir, nuit).
func _construire_cone() -> void:
	var portee := _portee()
	var maillage := ImmediateMesh.new()
	maillage.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := 16
	var demi := deg_to_rad(demi_angle_vision)
	for i in segments:
		var a1 := -demi + 2.0 * demi * i / segments
		var a2 := -demi + 2.0 * demi * (i + 1) / segments
		maillage.surface_add_vertex(Vector3.ZERO)
		maillage.surface_add_vertex(Vector3(sin(a1), 0, -cos(a1)) * portee)
		maillage.surface_add_vertex(Vector3(sin(a2), 0, -cos(a2)) * portee)
	maillage.surface_end()
	_cone.mesh = maillage


func _maj_jauge() -> void:
	# Le cône passe du jaune pâle au rouge avec le soupçon.
	_materiau_cone.albedo_color = Color(1, 0.95, 0.5, 0.3).lerp(Color(1, 0.15, 0.1, 0.45), soupcon)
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
	# Pris en pleine lecture : il lui arrache presque le document des mains.
	if LecteurDocument.est_actif():
		LecteurDocument.fermer()
	BoiteDialogue.dialogue_termine.connect(_apres_dialogue.bind(joueur), CONNECT_ONE_SHOT)
	BoiteDialogue.ouvrir(dialogue_pris)


func _apres_dialogue(_id: String, joueur: Node3D) -> void:
	if int(EtatJeu.lire("mefiance_garnison", 0)) >= mefiance_max:
		EtatJeu.ecrire("couverture_grillee", true)
	joueur.global_position = zone.sortie.global_position
	soupcon = 0.0
	etat = Etat.RONDE
	_a_pris = false
