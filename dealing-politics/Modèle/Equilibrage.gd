extends RefCounted
# Tous les nombres d'équilibrage du jeu et les formules qui les utilisent.

# Pour équilibrer le jeu, on ne modifie que ce fichier.
# Les méthodes sont "static" : on les appelle directement, sans .new(),
# par exemple Equilibrage.calculerFollowers(...)
class_name Equilibrage

# Poids du tirage de la rareté, dans l'ordre : [commun, peu commun, rare, épique, légendaire]
const POIDS_RARETE := [60, 30, 8, 1.8, 0.2]

# Poids du tirage de la rareté pour les cartes des boutiques.
# Pour l'instant identiques au deck gratuit : la boutique apporte plus de choix et des cartes
# toujours engagées (modérées ou extrêmes), pas plus de raretés.
const POIDS_RARETE_STORE := [60, 30, 8, 1.8, 0.2]

# Followers de base d'une carte selon sa rareté (indice = valeur de StructureCarte.Rarete).
# Échelle réaliste : une très bonne partie finit vers 100 000 à 230 000 followers,
# à comparer à Jean Massiet (environ 528 000 toutes plateformes, 266 000 sur Twitch).
const FOLLOWERS_PAR_RARETE := [1000, 3000, 8000, 20000, 50000]

# Multiplicateur selon l'extrémisme de la carte : [neutre, gauche ou droite, extrême]
# Une carte rare extrême rapporte donc plus qu'une carte rare neutre.
const MULTIPLICATEUR_EXTREMISME := [1.0, 1.5, 2.5]

# Plafond réaliste : le maximum théorique d'une partie (10 cartes légendaires extrêmes) doit rester
# sous les gros créateurs politiques (Thinkerview : environ 1,32 million sur YouTube, août 2026 ;
# HugoDécrypte : plus de 20 millions toutes plateformes, novembre 2025).
const PLAFOND_FOLLOWERS := 1_300_000

# Probabilité de backlash d'une carte, selon son extrémisme |orientation| : neutre, modérée, extrême
const PROBA_BACKLASH := [0.0, 0.10, 0.25]

# Part des followers "éloignés" de la carte qui partent quand il y a backlash
const PERTE_BACKLASH := 0.3

# Écart d'orientation à partir duquel un follower est "éloigné" de la carte (2 crans ou plus)
const ECART_BACKLASH := 2

# Pour le déroulement d'une partie (valeurs provisoires, à ajuster en testant)
const NB_TOURS := 10 # nombre de tours d'une partie
const TAILLE_MAIN := 4 # cartes proposées à chaque tour
const NB_OFFRES_STORE := 3 # cartes affichées dans une boutique
# Followers totaux nécessaires pour débloquer les boutiques
const SEUIL_STORES := 15000

# Argent : le joueur peut demander du soutien à ses followers à tout moment (dons, abonnements...).
# Les DEMANDES_SANS_LASSITUDE premières demandes sont gratuites ; ensuite les followers se lassent
# et PERTE_LASSITUDE de chaque catégorie de followers s'en va à chaque nouvelle demande.
const ARGENT_PAR_FOLLOWER := 0.10   # euros par follower
const BONUS_COHERENCE_ARGENT := 0.5   # jusqu'à +50 % quand le curseur est en butée
const VARIATION_ARGENT := 0.2   # le gain est multiplié par un nombre entre 0.8 et 1.2
const DEMANDES_SANS_LASSITUDE := 2
const PERTE_LASSITUDE := 0.25

# Nombre de backlashs à partir duquel l'organisation opposée au joueur ferme sa boutique
const SEUIL_BACKLASH_FERMETURE := 3

# Deck payant : des cartes rares ou épiques, achetées avec l'argent du joueur.
# Poids du tirage de la rareté : [commun, peu commun, rare, épique, légendaire]
const POIDS_RARETE_PAYANT := [0.0, 0.0, 80.0, 20.0, 0.0]
# Cartes proposées à chaque tour dans le deck payant
const NB_OFFRES_PAYANTES := 3
# Prix d'une carte payante selon sa rareté (indice = valeur de StructureCarte.Rarete).
const PRIX_PAR_RARETE := [500, 1500, 6000, 15000, 40000]

# Fidélité de l'audience : une carte éloignée de l'audience actuelle rapporte moins de followers.
# L'écart (0 à 4) est la distance entre l'orientation de la carte et l'orientation moyenne des followers.
# Jusqu'à ECART_SANS_PERTE, la carte rapporte tout ; au-delà, chaque cran en plus retire PERTE_PAR_ECART,
# mais jamais plus que COEFF_MINIMUM (la carte garde toujours au moins 25 % de ses followers).
const ECART_SANS_PERTE := 1.0
const PERTE_PAR_ECART := 0.25
const COEFF_MINIMUM := 0.25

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
	

# Probabilité de backlash (0.0 à 1.0) pour une carte d'orientation donnée.
# absi : gauche et droite ont le même risque (-2 et 2 donnent 2, -1 et 1 donnent 1).
static func risqueBacklash(orientation: int) -> float:
	return PROBA_BACKLASH[absi(orientation)]

# Orientation moyenne maximale qu'on peut atteindre, avec uniquement des cartes d'extrême droite.
# Elle sert à ramener le curseur entre -1 et +1 (voir Partie.positionCurseur).
# Avec REPARTITION actuelle : 0.70 × 2 + 0.25 × 1 + 0.05 × 0 = 1.65
static func orientationMoyenneMax() -> float:
	var somme := 0.0
	for i in range(5):
		# i - 2 : la catégorie 0 vaut -2, la 2 vaut 0, la 4 vaut +2
		somme += REPARTITION[4][i] * (i - 2)
	return somme

# Argent gagné en demandant du soutien aux followers.
# tirage : nombre entre 0 et 1 (donné par le controleur). 0 donne -20 %, 0.5 donne le gain normal, 1 donne +20 %.
# Exemple : 50 000 followers, curseur à 0.8, tirage 0.5 donne 50 000 × 0.10 × 1.4 = 7 000
static func gainDemandeArgent(totalFollowers: int, positionCurseur: float, tirage: float) -> int:
	# absf : un curseur à gauche ou à droite donne le même bonus
	var coherence := 1.0 + BONUS_COHERENCE_ARGENT * absf(positionCurseur)
	var variation := 1.0 - VARIATION_ARGENT + 2.0 * VARIATION_ARGENT * tirage
	# roundi plutôt que int : évite de perdre 1 € à cause des arrondis des nombres à virgule
	return roundi(totalFollowers * ARGENT_PAR_FOLLOWER * coherence * variation)


# Coefficient (de COEFF_MINIMUM à 1.0) appliqué aux followers d'une carte selon l'écart avec l'audience.
# Exemples : écart 1 donne 1.0, écart 2 donne 0.75, écart 3 donne 0.5, écart 4 donne 0.25
static func coefficientAudience(ecart: float) -> float:
	return maxf(COEFF_MINIMUM, 1.0 - PERTE_PAR_ECART * maxf(0.0, ecart - ECART_SANS_PERTE))
