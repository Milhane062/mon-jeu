extends Area3D
## Un document posé dans le décor (registre, lettre…) que le héros peut lire
## avec F. La lecture s'ouvre en grand et il en retient toutes les lignes.

## Fichier JSON du document (donnees/documents/).
@export_file("*.json") var fichier_document: String = ""

@onready var _invite: Label3D = $Invite

var _joueur_proche := false


func _ready() -> void:
	_invite.visible = false
	_invite.text = tr("INVITE_LIRE")
	body_entered.connect(func(corps): _changer_proximite(corps, true))
	body_exited.connect(func(corps): _changer_proximite(corps, false))


func _unhandled_input(event: InputEvent) -> void:
	if _joueur_proche and event.is_action_pressed("memoriser") \
			and not LecteurDocument.est_actif() and not BoiteDialogue.est_actif():
		get_viewport().set_input_as_handled()
		# Dans une zone interdite, le temps ne s'arrête pas pendant la lecture.
		LecteurDocument.ouvrir(fichier_document, not _dans_zone_interdite())


func _dans_zone_interdite() -> bool:
	for zone in get_overlapping_areas():
		if zone.has_method("est_zone_interdite"):
			return true
	return false


func _process(_delta: float) -> void:
	# Pas d'invite par-dessus un dialogue ou une lecture.
	_invite.visible = _joueur_proche and not BoiteDialogue.est_actif() \
			and not LecteurDocument.est_actif()


func _changer_proximite(corps: Node3D, proche: bool) -> void:
	if corps.is_in_group("joueur"):
		_joueur_proche = proche
