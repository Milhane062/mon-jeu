extends Area3D
## Une zone où le scribe n'a rien à faire (quartiers du commandant, archives
## fermées…). Hors de ces zones, les gardes ne le soupçonnent pas.
##
## Le nœud enfant « Sortie » (Marker3D) indique où le garde reconduit le
## héros quand il le prend.

## Vrai tant que le joueur est dans la zone.
var joueur_dedans := false

@onready var sortie: Marker3D = $Sortie


func _ready() -> void:
	body_entered.connect(func(corps): if corps.is_in_group("joueur"): joueur_dedans = true)
	body_exited.connect(func(corps): if corps.is_in_group("joueur"): joueur_dedans = false)


## Permet aux autres objets de reconnaître une zone interdite.
func est_zone_interdite() -> bool:
	return true
