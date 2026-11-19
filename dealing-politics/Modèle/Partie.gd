extends RefCounted
# État d'une partie : du début du mandat jusqu'à la présidentielle.
# Cette classe ne connaît ni la vue, ni le controleur, ni le générateur : elle ne fait que stocker et calculer.
# Utilisation : var partie := Partie.new()
class_name Partie

# Followers du joueur, rangés en 5 catégories, une par orientation :
# indice 0 = extrême gauche (-2), 1 = gauche(-1), 2 = neutre (0),3 = droite (+1), 4 = extrême droite (+2)
var followersParOrientation: Array[int] = [0, 0, 0, 0, 0]

# Nombre de tours restants
var toursRestants: int = Equilibrage.NB_TOURS

# Joue une carte : calcule ses followers (Equilibrage) et les ajoute aux 5 catégories.
# ne termine pas le tour : le controleur appelle ensuite finirTour().
func jouerCarte(uneCarte: StructureCarte) -> void:
	var total := Equilibrage.calculerFollowers(uneCarte.orientation, uneCarte.rarete)
	var repartition := Equilibrage.repartirFollowers(uneCarte.orientation, total)
	for i in range(5):
		followersParOrientation[i] += repartition[i]

# Termine le tour (que le joueur ait joué une carte ou passé)
func finirTour() -> void:
	toursRestants -= 1
