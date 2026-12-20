extends Node3D
## Scène de test : charge l'enquête factice au démarrage.

const ENQUETE_TEST := "res://donnees/enquetes/enquete_test.json"


func _ready() -> void:
	Enquete.charger(ENQUETE_TEST)
