extends CharacterBody3D
## Personnage joueur (provisoire : une capsule).
##
## Se déplace par rapport à la caméra : « avancer » = aller là où regarde
## la caméra. Seul le modèle visuel se tourne dans la direction de marche ;
## le corps physique, lui, ne tourne pas (sinon la caméra tournerait avec).

## Vitesse de marche, en mètres par seconde.
@export var vitesse_marche: float = 4.5
## Vitesse de course (touche Maj), en mètres par seconde.
@export var vitesse_course: float = 8.0
## Vitesse verticale donnée au moment du saut.
@export var force_saut: float = 5.0
## Gravité plus forte pendant la montée du saut (1 = gravité normale).
@export var multiplicateur_gravite_montee: float = 1.3
## Gravité encore plus forte en retombant : saut plus court et plus réaliste.
@export var multiplicateur_gravite_chute: float = 1.9
## Vitesse en position accroupie (touche C), en mètres par seconde.
@export var vitesse_accroupi: float = 2.2
## Rapidité pour atteindre la vitesse voulue (plus grand = plus nerveux).
@export var acceleration: float = 12.0
## Rapidité avec laquelle le modèle se tourne vers la direction de marche.
@export var vitesse_rotation_modele: float = 12.0

## Gravité lue dans les réglages du projet (Physique > 3D).
var _gravite: float = ProjectSettings.get_setting("physics/3d/default_gravity")

## Hauteur de la caméra (et de la tête) debout et accroupi, en mètres.
const HAUTEUR_TETE_DEBOUT := 1.6
const HAUTEUR_TETE_ACCROUPI := 0.95
const HAUTEUR_CORPS_DEBOUT := 1.8
const HAUTEUR_CORPS_ACCROUPI := 1.1
## Accroupi, la caméra reste un peu plus haut que la tête, pour voir
## par-dessus une barrière basse (comme dans la plupart des jeux d'infiltration).
const HAUTEUR_CAMERA_ACCROUPI := 1.45

@onready var _camera: Node3D = %CameraTroisiemePersonne
@onready var _modele: Node3D = %Modele
@onready var _collision: CollisionShape3D = $Collision

var _accroupi := false


func _ready() -> void:
	# La forme de collision est dupliquée pour pouvoir la modifier sans
	# toucher aux autres personnages qui utiliseraient la même ressource.
	_collision.shape = _collision.shape.duplicate()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("accroupir"):
		_accroupi = not _accroupi
		var forme: CapsuleShape3D = _collision.shape
		forme.height = HAUTEUR_CORPS_ACCROUPI if _accroupi else HAUTEUR_CORPS_DEBOUT
		_collision.position.y = forme.height / 2.0
		# Provisoire, en attendant de vraies animations : la capsule s'écrase.
		_modele.scale.y = HAUTEUR_CORPS_ACCROUPI / HAUTEUR_CORPS_DEBOUT if _accroupi else 1.0


## Vrai si le joueur est accroupi (plus discret, plus lent).
func est_accroupi() -> bool:
	return _accroupi


## Position de la tête, utilisée par les ennemis pour savoir s'ils le voient.
func position_tete() -> Vector3:
	return global_position + Vector3.UP * (HAUTEUR_TETE_ACCROUPI if _accroupi else HAUTEUR_TETE_DEBOUT)


func _physics_process(delta: float) -> void:
	# 1. Gravité : on tombe quand on n'est pas au sol, plus vite en descente.
	if not is_on_floor():
		var multiplicateur := multiplicateur_gravite_chute if velocity.y < 0.0 \
				else multiplicateur_gravite_montee
		velocity.y -= _gravite * multiplicateur * delta

	# 2. Saut.
	if Input.is_action_just_pressed("sauter") and is_on_floor() and not _accroupi \
			and not LecteurDocument.est_actif():
		velocity.y = force_saut

	# 3. Direction voulue, d'après les touches et l'orientation de la caméra.
	var entree := Input.get_vector("gauche", "droite", "avancer", "reculer")
	# En pleine lecture d'un document, on ne bouge pas.
	if LecteurDocument.est_actif():
		entree = Vector2.ZERO
	var base: Basis = _camera.orientation_horizontale()
	var direction := (base.x * entree.x + base.z * entree.y)
	direction.y = 0.0
	direction = direction.normalized() * minf(entree.length(), 1.0)

	# 4. Vitesse horizontale, avec un peu d'inertie pour que ce soit fluide.
	var vitesse := vitesse_course if Input.is_action_pressed("courir") else vitesse_marche
	if _accroupi:
		vitesse = vitesse_accroupi
	var cible := direction * vitesse
	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	horizontal = horizontal.lerp(cible, clampf(acceleration * delta, 0.0, 1.0))
	velocity.x = horizontal.x
	velocity.z = horizontal.z

	move_and_slide()

	# La caméra descend en douceur quand on s'accroupit.
	var hauteur_camera := HAUTEUR_CAMERA_ACCROUPI if _accroupi else HAUTEUR_TETE_DEBOUT - 0.1
	_camera.position.y = lerpf(_camera.position.y, hauteur_camera, clampf(10.0 * delta, 0.0, 1.0))

	# 5. Le modèle regarde dans la direction de marche.
	if direction.length() > 0.1:
		var angle_vise := atan2(-direction.x, -direction.z)
		_modele.rotation.y = lerp_angle(
			_modele.rotation.y, angle_vise,
			clampf(vitesse_rotation_modele * delta, 0.0, 1.0)
		)
