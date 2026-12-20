extends Area3D
## Objet posé dans le monde, que le joueur peut examiner (touche E)
## pour ajouter un élément à son carnet d'enquête.

## Identifiant de l'élément (tel qu'écrit dans le fichier de l'enquête).
@export var element_id: String = ""

@onready var _invite: Label3D = $Invite
@onready var _visuel: Node3D = $Visuel

var _joueur_proche := false


func _ready() -> void:
	_invite.text = tr("INTERACTION_EXAMINER")
	_invite.visible = false
	body_entered.connect(_sur_entree)
	body_exited.connect(_sur_sortie)


func _process(delta: float) -> void:
	# Petite rotation pour que l'objet se remarque pendant les tests.
	_visuel.rotate_y(delta * 1.2)


func _unhandled_input(event: InputEvent) -> void:
	if _joueur_proche and event.is_action_pressed("interagir"):
		Enquete.ajouter_element(element_id)
		queue_free()


func _sur_entree(corps: Node3D) -> void:
	if corps.is_in_group("joueur"):
		_joueur_proche = true
		_invite.visible = true


func _sur_sortie(corps: Node3D) -> void:
	if corps.is_in_group("joueur"):
		_joueur_proche = false
		_invite.visible = false
