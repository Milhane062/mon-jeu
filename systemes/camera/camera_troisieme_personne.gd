extends Node3D
## Caméra à la troisième personne.
##
## Structure de la scène :
##   CameraTroisiemePersonne (ce nœud) : tourne de gauche à droite (lacet)
##     └ Tangage : tourne de haut en bas
##         └ BrasRessort (SpringArm3D) : recule la caméra, mais la rapproche
##           │  automatiquement si un mur se trouve entre elle et le joueur
##             └ Camera3D
##
## La souris fait tourner la caméra. Échap libère la souris, un clic la reprend.

## Vitesse de rotation à la souris (en radians par pixel déplacé).
@export var sensibilite_souris: float = 0.003
## Angle minimal (regarder vers le bas), en degrés.
@export var angle_bas_max: float = -70.0
## Angle maximal (regarder vers le haut), en degrés.
@export var angle_haut_max: float = 35.0
## Distance normale entre la caméra et le personnage, en mètres.
@export var distance: float = 4.0

@onready var _tangage: Node3D = $Tangage
@onready var _bras: SpringArm3D = $Tangage/BrasRessort


func _ready() -> void:
	_bras.spring_length = distance
	# Le bras ne doit pas « cogner » contre le corps du joueur lui-même.
	var parent := get_parent()
	if parent is CollisionObject3D:
		_bras.add_excluded_object(parent.get_rid())
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	# Échap : libérer la souris (pour cliquer ailleurs, fermer la fenêtre…).
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return

	# Clic dans la fenêtre : reprendre le contrôle de la souris.
	if event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return

	# Mouvement de la souris : faire tourner la caméra.
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		tourner(event.relative.x * sensibilite_souris, event.relative.y * sensibilite_souris)


## Fait tourner la caméra (valeurs en radians). Séparé pour être réutilisable
## plus tard avec une manette.
func tourner(horizontal: float, vertical: float) -> void:
	rotation.y -= horizontal
	_tangage.rotation.x = clampf(
		_tangage.rotation.x - vertical,
		deg_to_rad(angle_bas_max),
		deg_to_rad(angle_haut_max)
	)


## Renvoie l'orientation horizontale de la caméra : le joueur s'en sert pour
## que « avancer » veuille dire « aller là où regarde la caméra ».
func orientation_horizontale() -> Basis:
	return global_transform.basis
