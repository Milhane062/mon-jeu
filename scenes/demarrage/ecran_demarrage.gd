extends Control
## Écran de démarrage de l'étape 0.
## Il sert uniquement à vérifier que le projet s'ouvre et se lance bien
## sur le PC de Milhane. Il sera remplacé par la vraie scène de jeu.

@onready var _titre: Label = %Titre
@onready var _message: Label = %Message
@onready var _version: Label = %Version
@onready var _aide: Label = %Aide


func _ready() -> void:
	# Tous les textes viennent de localisation/textes.csv (via tr()).
	_titre.text = tr("TITRE_PROVISOIRE")
	_message.text = tr("DEMARRAGE_OK")
	_version.text = tr("DEMARRAGE_VERSION") % Engine.get_version_info().string
	_aide.text = tr("DEMARRAGE_QUITTER")


func _unhandled_input(event: InputEvent) -> void:
	# Échap : quitter le jeu.
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
