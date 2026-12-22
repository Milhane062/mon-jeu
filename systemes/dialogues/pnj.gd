extends StaticBody3D
## Personnage non joueur (PNJ) provisoire : une capsule avec son nom au-dessus.
## Touche E à proximité : ouvre son dialogue.

## Fichier JSON du dialogue de ce personnage.
@export_file("*.json") var fichier_dialogue: String = ""
## Clé de texte du nom affiché au-dessus de sa tête.
@export var cle_nom: String = ""
## Couleur de la capsule (pour distinguer les personnages en test).
@export var couleur: Color = Color(0.3, 0.4, 0.6)

@onready var _nom: Label3D = $Nom
@onready var _invite: Label3D = $Invite
@onready var _corps: MeshInstance3D = $Corps

var _joueur_proche := false


func _ready() -> void:
	_nom.text = tr(cle_nom)
	_invite.text = tr("INVITE_PARLER")
	_invite.visible = false
	var materiau := StandardMaterial3D.new()
	materiau.albedo_color = couleur
	_corps.material_override = materiau
	$Zone.body_entered.connect(_sur_entree)
	$Zone.body_exited.connect(_sur_sortie)


func _unhandled_input(event: InputEvent) -> void:
	if _joueur_proche and event.is_action_pressed("interagir") and not BoiteDialogue.est_actif() \
			and not LecteurDocument.est_actif():
		get_viewport().set_input_as_handled()
		_invite.visible = false
		BoiteDialogue.dialogue_termine.connect(_sur_fin_dialogue, CONNECT_ONE_SHOT)
		BoiteDialogue.ouvrir(fichier_dialogue)


func _sur_fin_dialogue(_id: String) -> void:
	_invite.visible = _joueur_proche


func _sur_entree(corps: Node3D) -> void:
	if corps.is_in_group("joueur"):
		_joueur_proche = true
		_invite.visible = true


func _sur_sortie(corps: Node3D) -> void:
	if corps.is_in_group("joueur"):
		_joueur_proche = false
		_invite.visible = false
