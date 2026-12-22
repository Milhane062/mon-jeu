extends Label
## Affiche la méfiance de la garnison envers le scribe (dès qu'elle n'est
## plus nulle), en haut à droite de l'écran.

@export var maximum: int = 4


func _process(_delta: float) -> void:
	var niveau := int(EtatJeu.lire("mefiance_garnison", 0))
	visible = niveau > 0
	if EtatJeu.lire("couverture_grillee", false):
		text = tr("HUD_COUVERTURE_GRILLEE")
	else:
		text = tr("HUD_MEFIANCE_GARNISON") % [mini(niveau, maximum), maximum]
