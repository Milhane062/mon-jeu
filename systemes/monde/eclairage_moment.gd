extends Node
## Change la lumière et le ciel selon le moment de la journée (jour, soir,
## nuit), en douceur. À placer dans une scène qui a un soleil
## (DirectionalLight3D) et un WorldEnvironment avec un ciel procédural.
##
## Touche de test : T passe au moment suivant (à retirer plus tard : c'est
## l'histoire qui fera avancer le temps).

@export var soleil: DirectionalLight3D
@export var environnement: WorldEnvironment
## Durée de la transition entre deux moments, en secondes.
@export var duree_transition: float = 1.5

## Réglages de chaque moment : angle du soleil (degrés sous l'horizon > 0),
## couleur et force de la lumière, couleurs du ciel, lumière ambiante.
const REGLAGES := {
	"jour": { "angle": 45.0, "couleur": Color(1, 0.93, 0.82), "energie": 1.0,
		"haut": Color(0.22, 0.27, 0.36), "horizon": Color(0.62, 0.56, 0.5), "ambiance": 1.0,
		"brume": Color(0.55, 0.52, 0.5) },
	"soir": { "angle": 12.0, "couleur": Color(1, 0.62, 0.38), "energie": 0.8,
		"haut": Color(0.17, 0.16, 0.26), "horizon": Color(0.6, 0.42, 0.33), "ambiance": 0.8,
		"brume": Color(0.45, 0.38, 0.36) },
	"nuit": { "angle": 40.0, "couleur": Color(0.6, 0.7, 1.0), "energie": 0.35,
		"haut": Color(0.04, 0.06, 0.12), "horizon": Color(0.16, 0.19, 0.28), "ambiance": 1.6,
		"brume": Color(0.1, 0.12, 0.18) },
}

var _ciel: ProceduralSkyMaterial
var _tween: Tween


func _ready() -> void:
	_ciel = environnement.environment.sky.sky_material
	EtatJeu.moment_change.connect(_appliquer)
	_appliquer(EtatJeu.moment, true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("moment_suivant"):
		EtatJeu.moment_suivant()


func _appliquer(moment: String, immediat := false) -> void:
	var r: Dictionary = REGLAGES[moment]
	var rotation_cible := Vector3(deg_to_rad(-r["angle"]), soleil.rotation.y, 0.0)
	if _tween:
		_tween.kill()
	var duree := 0.0 if immediat else duree_transition
	_tween = create_tween().set_parallel()
	_tween.tween_property(soleil, "rotation", rotation_cible, duree)
	_tween.tween_property(soleil, "light_color", r["couleur"], duree)
	_tween.tween_property(soleil, "light_energy", r["energie"], duree)
	_tween.tween_property(_ciel, "sky_top_color", r["haut"], duree)
	_tween.tween_property(_ciel, "sky_horizon_color", r["horizon"], duree)
	_tween.tween_property(_ciel, "ground_horizon_color", r["horizon"], duree)
	_tween.tween_property(environnement.environment, "ambient_light_energy", r["ambiance"], duree)
	_tween.tween_property(environnement.environment, "fog_light_color", r["brume"], duree)
