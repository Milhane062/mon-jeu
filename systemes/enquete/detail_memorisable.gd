extends Area3D
## Un détail du décor que le héros peut fixer dans sa mémoire (touche F) :
## une affiche, un document, une trace… Rien n'est ramassé : l'objet reste
## en place (un espion ne laisse pas de trace).

## Identifiant du souvenir (tel qu'écrit dans le fichier de l'enquête).
@export var souvenir_id: String = ""

@onready var _invite: Label3D = $Invite

var _joueur_proche := false


func _ready() -> void:
	_invite.visible = false
	body_entered.connect(_sur_entree)
	body_exited.connect(_sur_sortie)


func _unhandled_input(event: InputEvent) -> void:
	if _joueur_proche and event.is_action_pressed("memoriser"):
		Enquete.ajouter_souvenir(souvenir_id)
		_maj_invite()
		get_viewport().set_input_as_handled()


func _maj_invite() -> void:
	_invite.text = tr("INVITE_MEMORISE") if Enquete.est_connu(souvenir_id) else tr("INVITE_MEMORISER")


func _sur_entree(corps: Node3D) -> void:
	if corps.is_in_group("joueur"):
		_joueur_proche = true
		_maj_invite()
		_invite.visible = true


func _sur_sortie(corps: Node3D) -> void:
	if corps.is_in_group("joueur"):
		_joueur_proche = false
		_invite.visible = false
