extends Label
## Petit texte d'aide affichant les commandes (textes dans localisation/textes.csv).


func _ready() -> void:
	text = "\n".join([
		tr("AIDE_DEPLACER"),
		tr("AIDE_COURIR"),
		tr("AIDE_SAUTER"),
		tr("AIDE_ACCROUPIR"),
		tr("AIDE_CAMERA"),
		tr("AIDE_SOURIS"),
		tr("AIDE_PARLER"),
		tr("AIDE_MEMORISER"),
		tr("AIDE_CARNET"),
		tr("AIDE_MOMENT"),
	])
