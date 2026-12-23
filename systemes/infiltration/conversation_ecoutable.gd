extends Node3D
## Une conversation entre deux personnages, que le héros peut écouter en
## cachette.
##
## - De loin : une bulle « … » flotte au-dessus d'eux (ils parlent, mais on
##   n'entend rien).
## - Dans la zone d'écoute, **sans être vu** : les répliques s'affichent en
##   sous-titres en bas de l'écran (avec le nom de celui qui parle, et un
##   petit « … » au-dessus de lui). Tout ce qui est entendu est retenu ;
##   F marque la réplique affichée.
## - La conversation n'a lieu qu'à certains moments de la journée
##   (`moments`), sinon les personnages ne sont pas là.
## - **Repéré** (trop près, ou visible dans leur champ de vision) : ils se
##   taisent et réagissent. Ils reprennent un peu plus tard, une fois le
##   héros parti.
##
## « Vu » = l'un des deux regarde à peu près dans la direction du héros
## (cône de vision) ET rien ne bloque la ligne entre ses yeux et la tête du
## héros. Accroupi derrière une barrière basse, la tête du héros est cachée.

## Fichier JSON de la conversation (répliques, réaction si repéré).
@export_file("*.json") var fichier: String = ""
## Rayon dans lequel on entend la conversation, en mètres.
@export var rayon_ecoute: float = 7.0
## En dessous de cette distance, on est forcément repéré.
@export var distance_trop_pres: float = 2.5
## Demi-angle du champ de vision des personnages, en degrés.
@export var demi_angle_vision: float = 60.0
## Durée d'affichage de chaque réplique, en secondes.
@export var duree_replique: float = 4.0
## Pause avant que la conversation ne reprenne depuis le début.
@export var pause_avant_reprise: float = 12.0
## Moments de la journée où la conversation a lieu (vide = toujours).
@export var moments: PackedStringArray = []

@onready var _personnages: Array[Node3D] = [$Personnage1, $Personnage2]
@onready var _bulle: Label3D = $Bulle
@onready var _sous_titre: PanelContainer = %SousTitre
@onready var _nom_parleur: Label = %NomParleur
@onready var _texte_replique: Label = %TexteReplique
@onready var _invite: Label = %InviteMemoire

enum Etat { PARLE, PAUSE }

var _donnees: Dictionary = {}
var _etat := Etat.PARLE
var _index := 0
var _chrono := 0.0
var _souvenir_affiche := ""


func _ready() -> void:
	_donnees = JSON.parse_string(FileAccess.get_file_as_string(fichier))
	# Les deux personnages se font face.
	_personnages[0].look_at(_personnages[1].global_position, Vector3.UP)
	_personnages[1].look_at(_personnages[0].global_position, Vector3.UP)
	_effacer_repliques()
	EtatJeu.moment_change.connect(func(_m): _verifier_moment())
	_verifier_moment()


## Présents seulement aux bons moments de la journée.
func _verifier_moment() -> void:
	var present := moments.is_empty() or EtatJeu.moment in moments
	visible = present
	process_mode = Node.PROCESS_MODE_INHERIT if present else Node.PROCESS_MODE_DISABLED
	for personnage in _personnages:
		personnage.get_node("Collision").disabled = not present
	if not present:
		_effacer_repliques()
		_etat = Etat.PARLE
		_index = 0
		_chrono = 0.0


func _process(delta: float) -> void:
	var joueur := _trouver_joueur()
	_chrono += delta

	if _etat == Etat.PAUSE:
		_bulle.visible = false
		_souvenir_affiche = ""
		if _chrono >= pause_avant_reprise and (joueur == null or not _dans_zone(joueur)):
			_etat = Etat.PARLE
			_index = 0
			_chrono = 0.0
			_effacer_repliques()
		return

	# Ils parlent : on avance dans les répliques (que le héros écoute ou non).
	if _chrono >= duree_replique:
		_chrono = 0.0
		_index += 1
		if _index >= _donnees["repliques"].size():
			_passer_en_pause()
			return

	var ecoute := joueur != null and _dans_zone(joueur)
	if ecoute and _est_repere(joueur):
		_reagir()
		return

	_effacer_repliques()
	_bulle.visible = true
	if not ecoute:
		_bulle.position = Vector3(0, 2.4, 0)
		_bulle.font_size = 120
		return
	# Sous-titres + petit « … » au-dessus de celui qui parle.
	var replique: Dictionary = _donnees["repliques"][_index]
	var qui := int(replique["qui"])
	_bulle.position = _personnages[qui].position + Vector3(0, 2.2, 0)
	_bulle.font_size = 70
	_afficher(tr(_donnees["noms"][qui]), tr(replique["texte"]))
	_souvenir_affiche = replique.get("souvenir", "%s:%d" % [_donnees["id"], _index])
	if not Enquete.est_connu(_souvenir_affiche):
		Enquete.retenir_paroles(_souvenir_affiche, tr(_donnees["noms"][qui]),
				tr(replique["texte"]), _donnees, replique)
	_invite.text = tr("INVITE_MARQUE") if Enquete.est_marque(_souvenir_affiche) else tr("INVITE_MARQUER")
	_invite.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if _souvenir_affiche != "" and event.is_action_pressed("memoriser"):
		Enquete.basculer_marque(_souvenir_affiche)
		get_viewport().set_input_as_handled()


## Repéré : ils se taisent, l'un d'eux réagit, puis pause.
func _reagir() -> void:
	_effacer_repliques()
	_afficher(tr(_donnees["noms"][0]), tr(_donnees["reaction_repere"]))
	_passer_en_pause()
	# La réaction reste affichée quelques secondes.
	get_tree().create_timer(3.0).timeout.connect(func():
		if _etat == Etat.PAUSE: _sous_titre.visible = false)


func _passer_en_pause() -> void:
	_etat = Etat.PAUSE
	_chrono = 0.0
	_souvenir_affiche = ""
	_bulle.visible = false


func _afficher(nom: String, texte: String) -> void:
	_nom_parleur.text = nom
	_texte_replique.text = texte
	_invite.visible = false
	_sous_titre.visible = true


func _effacer_repliques() -> void:
	_sous_titre.visible = false
	_invite.visible = false
	_souvenir_affiche = ""


func _trouver_joueur() -> Node3D:
	return get_tree().get_first_node_in_group("joueur")


func _dans_zone(joueur: Node3D) -> bool:
	return joueur.global_position.distance_to(global_position) <= rayon_ecoute


func _est_repere(joueur: Node3D) -> bool:
	var tete: Vector3 = joueur.position_tete()
	for personnage in _personnages:
		var yeux := personnage.global_position + Vector3.UP * 1.6
		if yeux.distance_to(tete) <= distance_trop_pres:
			return true
		# Le héros est-il dans son champ de vision ?
		var vers_joueur := (tete - yeux).normalized()
		var devant := -personnage.global_transform.basis.z
		if rad_to_deg(devant.angle_to(vers_joueur)) > demi_angle_vision:
			continue
		# Rien ne bloque la vue ? (on ignore les corps des deux personnages)
		var requete := PhysicsRayQueryParameters3D.create(yeux, tete)
		requete.exclude = [joueur.get_rid()] + _personnages.map(func(p): return p.get_rid())
		if get_world_3d().direct_space_state.intersect_ray(requete).is_empty():
			return true
	return false
