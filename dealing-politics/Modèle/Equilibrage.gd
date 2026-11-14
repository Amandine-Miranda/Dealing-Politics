extends RefCounted
# Tous les nombres d'équilibrage du jeu et les formules qui les utilisent.

# Pour équilibrer le jeu, on ne modifie que ce fichier.
# Les méthodes sont "static" : on les appelle directement, sans .new(),
# par exemple Equilibrage.calculerFollowers(...)
class_name Equilibrage

# Poids du tirage de la rareté, dans l'ordre : [commun, peu commun, rare, épique, légendaire]
const POIDS_RARETE := [60, 30, 8, 1.8, 0.2]

# Poids du tirage de la rareté pour les cartes des boutiques : plus souvent rares que le deck gratuit
const POIDS_RARETE_STORE := [10, 30, 35, 20, 5]

# Followers rapportés par une carte selon sa rareté : [commun, peu commun, rare, épique, légendaire]
const FOLLOWERS_PAR_RARETE := [10, 30, 80, 200, 500]

# Multiplicateur selon l'extrémisme de la carte : [neutre, gauche ou droite, extrême]
# Une carte rare extrême rapporte donc plus qu'une carte rare neutre.
const MULTIPLICATEUR_EXTREMISME := [1.0, 1.5, 2.5]

# Total de followers rapportés par une carte : base selon la rareté, multipliée selon l'extrémisme.
static func calculerFollowers(orientation: int, rarete: int) -> int:
	# absi donne la valeur absolue de l'orientation : (-2, -1, 0, 1, 2) donne (2, 1, 0, 1, 2),
	# c'est-à-dire l'extrémisme : 0 (neutre), 1 (gauche ou droite), 2 (extrême)
	return int(FOLLOWERS_PAR_RARETE[rarete] * MULTIPLICATEUR_EXTREMISME[absi(orientation)])
