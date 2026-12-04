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
# ne termine pas le tour ! le controleur appelle ensuite finirTour().
func jouerCarte(uneCarte: StructureCarte) -> void:
	var total := Equilibrage.calculerFollowers(uneCarte.orientation, uneCarte.rarete)
	var repartition := Equilibrage.repartirFollowers(uneCarte.orientation, total)
	for i in range(5):
		followersParOrientation[i] += repartition[i]

# Termine le tour (que le joueur ait joué une carte ou passé)
func finirTour() -> void:
	toursRestants -= 1

# Total de tous les followers
func totalFollowers() -> int:
	var total := 0
	for nombre in followersParOrientation:
		total+= nombre
	return total

# Followers d'une orientation précise, de -2 (extrême gauche) à +2 (extrême droite)
func followersDe(orientation: int)-> int:
	return followersParOrientation[orientation + 2]

# Part d'une catégorie dans le total, en pourcentage (0.0 à 100.0)
# renvoie 0.0 si la partie n'a pas encore de followers (évite de diviser par 0)
func pourcentageDe(orientation: int) -> float:
	var total := totalFollowers()
	if total == 0:
		return 0.0
	return 100.0 * followersDe(orientation)/total

# Orientation moyenne pondérée des followers, ramenée sur une échelle de 0.0 à 100.0.
# 50.0 représente le centre/neutre. Renvoie 50.0 par défaut s'il n'y a aucun follower.
func orientationMoyenne() -> float:
	var total := totalFollowers()
	if total == 0:
		return 50.0
	
	# Somme pondérée des orientations (-2 à +2)
	var sommePonderee := 0.0
	for orientation in range(-2, 3):
		sommePonderee += orientation * followersDe(orientation)
	
	# Score moyen entre -2.0 et +2.0
	var moyenne := sommePonderee / float(total)
	
	# Conversion de [-2.0, 2.0] vers l'intervalle [0.0, 100.0]
	return (moyenne + 2.0) * 25.0

# Calcule et renvoie le nombre de followers qu'une carte donnée rapporterait
func followersDeLaCarte(uneCarte: StructureCarte) -> int:
	return Equilibrage.calculerFollowers(uneCarte.orientation, uneCarte.rarete)

# Numéro du tour en cours, de 1 à 10 (pour afficher "tour 3 / 10")
# à ne pas appeler quand la partie est terminée : il renverrait 11 !!!
func numeroTour() -> int:
	return Equilibrage.NB_TOURS - toursRestants + 1

# Les boutiques s'ouvrent quand le joueur a assez de followers au total !
func storesDebloques()-> bool:
	return totalFollowers() >= Equilibrage.SEUIL_STORES

# La partie est finie quand il ne reste plus de tour : le controleur affiche alors l'écran de fin
func estTerminee() -> bool:
	return toursRestants <= 0
