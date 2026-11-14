extends RefCounted
# pour pouvoir utiliser la classe où l'on souhaite, avec : GenerateurCartes.new()
class_name GenerateurCartes

# Poids par rareté d'une carte dans cet ordre : [commun, peu commun, rare, épique, légendaire]
var poidsRarete := PackedFloat32Array([60, 30, 8, 1.8, 0.2])

# génère un nombre aléatoire
# utilisé dans les méthodes pour tirer la rareté et l'orientation
var generateurAleatoire := RandomNumberGenerator.new()

# Tire une rareté (0 à 4) selon les poids définis dans le tableau poidsRarete
func choixRarete() -> int:
	return generateurAleatoire.rand_weighted(poidsRarete)

	
# Tire une orientation (-2 à +2), chaque orientation a la même chance
func choixOrientation() -> int:
	return generateurAleatoire.randi_range(-2, 2)
