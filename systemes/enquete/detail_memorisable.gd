extends Area3D
## Un détail du décor que le héros peut examiner (touche F) : une affiche, une
## trace… Il s'affiche en grand et il est aussitôt retenu. Rien n'est ramassé :
## l'objet reste en place (un espion ne laisse pas de trace).

## Identifiant du souvenir (tel qu'écrit dans le fichier de l'enquête).
@export var souvenir_id: String = ""

@onready var _invite: Label3D = $Invite

var _joueur_proche := false


func _ready() -> void:
	_invite.visible = false
	_invite.text = tr("INVITE_EXAMINER")
	body_entered.connect(func(corps): _changer_proximite(corps, true))
	body_exited.connect(func(corps): _changer_proximite(corps, false))


func _unhandled_input(event: InputEvent) -> void:
	if _joueur_proche and event.is_action_pressed("memoriser") \
			and not LecteurDocument.est_actif() and not BoiteDialogue.est_actif():
		get_viewport().set_input_as_handled()
		var def := Enquete.definition(souvenir_id)
		LecteurDocument.ouvrir_page({
			"id": souvenir_id, "titre": def["titre"],
			"lignes": [{ "id": souvenir_id, "texte": def["texte"] }],
		})


func _process(_delta: float) -> void:
	# Pas d'invite par-dessus un dialogue ou une lecture.
	_invite.visible = _joueur_proche and not BoiteDialogue.est_actif() \
			and not LecteurDocument.est_actif()


func _changer_proximite(corps: Node3D, proche: bool) -> void:
	if corps.is_in_group("joueur"):
		_joueur_proche = proche
