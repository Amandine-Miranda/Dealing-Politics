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

# Pour le déroulement d'une partie (valeurs provisoires, à ajuster en testant) ---
const NB_TOURS := 10          # nombre de tours d'une partie
const TAILLE_MAIN := 4        # cartes proposées à chaque tour
const NB_OFFRES_STORE := 3    # cartes affichées dans une boutique
const SEUIL_STORES := 150     # total de followers à atteindre pour débloquer les boutiques

# Répartition des followers selon l'orientation de la carte.
# Chaque ligne = l'orientation de la carte (extrême gauche, gauche, neutre, droite, extrême droite).
# Chaque colonne = la catégorie de followers touchée, dans le même ordre.
# Chaque ligne fait 1.0 (100 %). Valeurs provisoires, à ajuster en testant.
const REPARTITION := [
	[0.70, 0.25, 0.05, 0.00, 0.00],  # carte d'extrême gauche
	[0.10, 0.70, 0.20, 0.00, 0.00],  # carte de gauche
	[0.00, 0.10, 0.80, 0.10, 0.00],  # carte neutre
	[0.00, 0.00, 0.20, 0.70, 0.10],  # carte de droite
	[0.00, 0.00, 0.05, 0.25, 0.70],  # carte d'extrême droite
]

# Total de followers rapportés par une carte : base selon la rareté, multipliée selon l'extrémisme.
static func calculerFollowers(orientation: int, rarete: int) -> int:
	# absi donne la valeur absolue de l'orientation : (-2, -1, 0, 1, 2) donne (2, 1, 0, 1, 2),
	# c'est-à-dire l'extrémisme : 0 (neutre), 1 (gauche ou droite), 2 (extrême)
	return int(FOLLOWERS_PAR_RARETE[rarete] * MULTIPLICATEUR_EXTREMISME[absi(orientation)])

# Répartit le total de followers d'une carte entre les 5 catégories :
# [extrême gauche, gauche, neutre, droite, extrême droite]
# Exemple : repartirFollowers(2, 1250) donne [0, 0, 63, 313, 874]
static func repartirFollowers(orientation: int, total: int) -> Array[int]:
	# Le résultat : 5 cases, une par catégorie, toutes à 0 au départ
	var resultat: Array[int] = [0, 0, 0, 0, 0]

	# On récupère la ligne de REPARTITION qui correspond à l'orientation de la carte.
	# L'orientation va de -2 à 2 mais les lignes sont numérotées de 0 à 4,
	# d'où le "+ 2" (extrême gauche -2 → ligne 0, neutre 0 → ligne 2, extrême droite 2 → ligne 4)
	var ligne: Array = REPARTITION[orientation + 2]

	# Compte combien de followers on a déjà donnés aux autres catégories
	var distribues := 0

	# On parcourt les 5 catégories (0 à 4)
	for i in range(5):
		# On saute la catégorie de la carte elle-même : elle sera calculée à la fin
		if i != orientation + 2:
			# Part de cette catégorie = total × son pourcentage, arrondi à l'entier le plus proche
			resultat[i] = roundi(total * ligne[i])
			# On note ce qu'on vient de distribuer
			distribues += resultat[i]

	# La catégorie de la carte reçoit tout ce qui reste.
	# Ça garantit que la somme des 5 cases est toujours exactement égale à "total" :
	# aucun follower perdu à cause des arrondis.
	resultat[orientation + 2] = total - distribues

	return resultat
