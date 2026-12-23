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
var _id_dialogue := ""


func _ready() -> void:
	_nom.text = tr(cle_nom)
	_invite.text = tr("INVITE_PARLER")
	_invite.visible = false
	var donnees = JSON.parse_string(FileAccess.get_file_as_string(fichier_dialogue))
	if typeof(donnees) == TYPE_DICTIONARY:
		_id_dialogue = donnees.get("id", "")
	var materiau := StandardMaterial3D.new()
	materiau.albedo_color = couleur
	_corps.material_override = materiau
	$Zone.body_entered.connect(_sur_entree)
	$Zone.body_exited.connect(_sur_sortie)


func _unhandled_input(event: InputEvent) -> void:
	if _joueur_proche and event.is_action_pressed("interagir") and not BoiteDialogue.est_actif() \
			and not LecteurDocument.est_actif() and not BoiteDialogue.est_muet(_id_dialogue):
		get_viewport().set_input_as_handled()
		_invite.visible = false
		BoiteDialogue.dialogue_termine.connect(_sur_fin_dialogue, CONNECT_ONE_SHOT)
		BoiteDialogue.ouvrir(fichier_dialogue)


func _sur_fin_dialogue(_id: String) -> void:
	_maj_invite()
	_invite.visible = _joueur_proche


## « [E] Parler », ou « Ne veut plus te parler » si le personnage s'est muré.
func _maj_invite() -> void:
	_invite.text = tr("INVITE_NE_PARLE_PLUS") if BoiteDialogue.est_muet(_id_dialogue) \
			else tr("INVITE_PARLER")


func _sur_entree(corps: Node3D) -> void:
	if corps.is_in_group("joueur"):
		_joueur_proche = true
		_maj_invite()
		_invite.visible = true


func _sur_sortie(corps: Node3D) -> void:
	if corps.is_in_group("joueur"):
		_joueur_proche = false
		_invite.visible = false
