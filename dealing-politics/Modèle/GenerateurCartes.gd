extends RefCounted
# pour pouvoir utiliser la classe où l'on souhaite, avec : GenerateurCartes.new()
class_name GenerateurCartes

# Les deux types de pioches possibles :
enum TypePioche {CLASSIQUE, PAYANT}

# Poids par rareté d'une carte dans cet ordre : [commun, peu commun, rare, épique, légendaire]
var poidsPiocheClassique := PackedFloat32Array([60, 30, 8, 1.8, 0.2])

# seul le rapport entre les nombres compte (ils n'ont pas besoin de faire 100).
# on a 3 fois plus de chance de tomber sur une légendaire (15) que sur une commune (5)
var poidsPiochePayant := PackedFloat32Array([5, 20, 35, 25, 15])

# génère un nombre aléatoire
# utilisé dans les méthodes pour tirer la rareté et l'orientation
var generateurAleatoire := RandomNumberGenerator.new()

# Tire une rareté (0 à 4) selon le type de pioche
func choixRarete(typePioche: int) -> int:
	#  type de tableau exigé par rand_weighted (avec des floats et renvoie un int)
	# et plus joli pour les pourcentages => 0,2%...
	var poids: PackedFloat32Array
	if typePioche == TypePioche.CLASSIQUE:
		poids = poidsPiocheClassique
	else:
		poids = poidsPiochePayant
	return generateurAleatoire.rand_weighted(poids)

# Définit l'orientation de la carte piochée : 0 gauche, 1 droite
func choixOrientation() -> int:
	return generateurAleatoire.randi_range(0, 1)

# Renvoie une carte au hasard parmi celles de la case (orientation, rarete)
func creerCarte(orientation: int, rarete: int) -> StructureCarte:
	# vérifie que l’orientation est bien 0 ou 1, et que la rareté existe dans la liste de ce bord (de 0 à 4)
	assert(orientation >= 0 and orientation < tabCartes.size() and rarete >= 0 and rarete < tabCartes[orientation].size(), "Coordonnées invalides : (%d, %d)" % [orientation, rarete])
	
	# vérifie que la liste de cette case n’est pas vide (qu'il y a bien une carte)
	assert(tabCartes[orientation][rarete].size() > 0, "Aucune carte pour (%d, %d)" % [orientation, rarete])
	
	# choisit une carte au hasard dans la liste de la case, avec la même chance pour chacune.
	return tabCartes[orientation][rarete].pick_random()
