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

# Nombre de backlashs subis pendant la partie (sert au verdict de fin et à la fermeture des boutiques)
var nbBacklashs: int = 0

# Pour le bilan de fin de partie : cartes jouées, dont celles proches de l'audience du moment,
# et followers perdus à cause des backlashs
var nbCartesJouees: int = 0
var nbCartesCoherentes: int = 0
var followersPerdus: int = 0

# Boutiques fermées par leur organisation. Indice = StructureCarte.Organisme (AUCUN, CNC, SPONSORS)
var storesFermes: Array[bool] = [false, false, false]

# Joue une carte : ajoute ses followers aux 5 catégories (calcul dans Equilibrage).
# tirage : un nombre au hasard entre 0 et 1 donné par le controleur (randf()).
# Si tirage < risque de la carte, il y a backlash : les followers éloignés de la carte partent.
# tirage = 1.0 (valeur par défaut) : jamais de backlash.
# Renvoie le nombre de followers perdus (0 s'il n'y a pas de backlash).
# Ne termine pas le tour ! le controleur appelle ensuite finirTour().
func jouerCarte(uneCarte: StructureCarte, tirage: float = 1.0) -> int:
	# Pour le bilan : cette carte est-elle proche de l'audience du moment ? (on regarde avant d'ajouter ses followers)
	# Premier tour : l'audience est vide, la carte est cohérente par définition.
	nbCartesJouees += 1
	if totalFollowers() == 0 or ecartAvecAudience(uneCarte) <= Equilibrage.ECART_SANS_PERTE:
		nbCartesCoherentes += 1
	var total := followersRapportes(uneCarte)
	var repartition := Equilibrage.repartirFollowers(uneCarte.orientation, total)
	for i in range(5):
		followersParOrientation[i] += repartition[i]
	if tirage < risqueBacklash(uneCarte):
		nbBacklashs += 1
		var perdu := perdreFollowersEloignes(uneCarte.orientation)
		followersPerdus += perdu
		# on regarde le curseur après la perte : c'est le camp actuel du joueur
		fermerStoreOppose()
		return perdu
	return 0

# Risque de backlash si on joue cette carte (0.0 à 1.0) : la vue peut l'afficher sur la carte
func risqueBacklash(uneCarte: StructureCarte) -> float:
	return Equilibrage.risqueBacklash(uneCarte.orientation)

# Backlash : les followers éloignés de l'orientation de la carte quittent le joueur.
# Renvoie le nombre de followers perdus.
func perdreFollowersEloignes(orientation: int) -> int:
	var perdu := 0
	for i in range(5):
		# i est l'indice de la catégorie, orientation + 2 celui de la carte
		if absi(i - (orientation + 2)) >= Equilibrage.ECART_BACKLASH:
			var part := roundi(followersParOrientation[i] * Equilibrage.PERTE_BACKLASH)
			followersParOrientation[i] -= part
			perdu += part
	return perdu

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

# Orientation moyenne de tous les followers, de -2.0 à +2.0 (0.0 si aucun follower)
func orientationMoyenne() -> float:
	var total := totalFollowers()
	if total == 0:
		return 0.0
	var somme := 0
	for i in range(5):
		somme += followersParOrientation[i] * (i - 2)
	return float(somme) / total

# Position du curseur gauche-droite, de -1.0 (tout à gauche) à +1.0 (tout à droite), 0.0 au départ.
# C'est l'orientation moyenne ramenée à ce qu'on peut vraiment atteindre (Equilibrage.orientationMoyenneMax).
# clampf : à cause des arrondis, on pourrait dépasser 1.0 de très peu, donc on coupe à -1 et +1.
func positionCurseur() -> float:
	return clampf(orientationMoyenne() / Equilibrage.orientationMoyenneMax(), -1.0, 1.0)
	
# Trop de backlashs : l'organisation opposée au camp du joueur ferme sa boutique (pour le reste de la partie).
# Joueur à gauche (curseur négatif) : les sponsors ferment. Joueur à droite : le CNC ferme.
func fermerStoreOppose() -> void:
	if nbBacklashs < Equilibrage.SEUIL_BACKLASH_FERMETURE:
		return
	if positionCurseur() < 0.0:
		storesFermes[StructureCarte.Organisme.SPONSORS] = true
	elif positionCurseur() > 0.0:
		storesFermes[StructureCarte.Organisme.CNC] = true

# Une boutique est disponible si les boutiques sont débloquées et que cette organisation ne l'a pas fermée
func storeDisponible(organisme: int) -> bool:
	return storesDebloques() and not storesFermes[organisme]

# Followers que rapporterait cette carte à l'audience actuelle (sans la jouer) :
# les followers de base, réduits si la carte est loin de l'orientation moyenne de l'audience.
func followersRapportes(uneCarte: StructureCarte) -> int:
	var total := Equilibrage.calculerFollowers(uneCarte.orientation, uneCarte.rarete)
	# Audience vide (premier tour) : pas d'écart, la carte rapporte tout
	if totalFollowers() == 0:
		return total
	return int(total * Equilibrage.coefficientAudience(ecartAvecAudience(uneCarte)))

# Écart entre l'orientation d'une carte et l'orientation moyenne de l'audience (de 0.0 à 4.0)
func ecartAvecAudience(uneCarte: StructureCarte) -> float:
	return absf(uneCarte.orientation - orientationMoyenne())

# Part des followers aux deux extrêmes (extrême gauche + extrême droite), en pourcentage (0.0 à 100.0)
func partExtreme() -> float:
	return pourcentageDe(StructureCarte.Orientation.EXTREME_GAUCHE) + pourcentageDe(StructureCarte.Orientation.EXTREME_DROITE)

# Cohérence de la partie, de 0.0 à 1.0 : part des cartes jouées qui étaient proches de l'audience du moment.
# Renvoie 0.0 si aucune carte n'a été jouée (évite de diviser par 0)
func coherence() -> float:
	if nbCartesJouees == 0:
		return 0.0
	return float(nbCartesCoherentes) / nbCartesJouees
	

# Vrai si la ligne de la partie était claire : assez de cartes proches de l'audience du moment
func estCoherente() -> bool:
	return coherence() >= Equilibrage.SEUIL_COHERENCE_BILAN

# Voix estimées à l'élection : une petite part des followers.
# Le taux est plus haut si la ligne est cohérente et que les backlashs sont restés rares.
func voixEstimees() -> int:
	var taux := Equilibrage.TAUX_INFLUENCE
	if estCoherente() and nbBacklashs < Equilibrage.SEUIL_BACKLASH_FERMETURE:
		taux = Equilibrage.TAUX_INFLUENCE_COHERENT
	return roundi(totalFollowers() * taux)

# Nombre de boutiques fermées à cause des backlashs
func nbStoresFermes() -> int:
	return storesFermes.count(true)

# Phrase qui résume la partie, selon la part d'extrêmes et la cohérence
func verdict() -> String:
	var extreme := partExtreme() >= Equilibrage.SEUIL_PART_EXTREME
	if extreme and not estCoherente():
		return "Tout le monde parle de toi, tu as fait le buzz ! Cela dit, personne ne saurait dire ce que tu défends."
	if extreme:
		return "Tes fans les plus radicaux te suivent partout. Est-ce que ton buzz ne serait que superficiel ?"
	if not estCoherente():
		return "Un jour à gauche, le lendemain à droite : ton audience a fini par décrocher..."
	return "Moins de bruit, moins de followers, mais tes fans te suivront jusque dans l'urne."
