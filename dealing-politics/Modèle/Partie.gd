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

# Nombre de backlashs subis pendant la partie (servira à la monétisation et au verdict de fin)
var nbBacklashs: int = 0

# Argent du joueur (en euros)
var argent: int = 0

# Nombre de fois où le joueur a demandé du soutien à ses followers
var nbDemandes: int = 0

# Boutiques fermées par leur organisation. Indice = StructureCarte.Organisme (AUCUN, CNC, SPONSORS)
var storesFermes: Array[bool] = [false, false, false]

# Joue une carte : ajoute ses followers aux 5 catégories (calcul dans Equilibrage).
# tirage : un nombre au hasard entre 0 et 1 donné par le controleur (randf()).
# Si tirage < risque de la carte, il y a backlash : les followers éloignés de la carte partent.
# tirage = 1.0 (valeur par défaut) : jamais de backlash.
# Renvoie le nombre de followers perdus (0 s'il n'y a pas de backlash).
# Ne termine pas le tour ! le controleur appelle ensuite finirTour().
func jouerCarte(uneCarte: StructureCarte, tirage: float = 1.0) -> int:
	var total := followersRapportes(uneCarte)
	var repartition := Equilibrage.repartirFollowers(uneCarte.orientation, total)
	for i in range(5):
		followersParOrientation[i] += repartition[i]
	if tirage < risqueBacklash(uneCarte):
		nbBacklashs += 1
		var perdu := perdreFollowersEloignes(uneCarte.orientation)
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

# Le joueur peut demander du soutien à ses followers à tout moment, tant que la partie n'est pas finie
func peutDemanderArgent() -> bool:
	return not estTerminee()

# Demande du soutien aux followers. Le gain dépend du nombre de followers, de la cohérence de l'audience
# (curseur) et d'un peu de hasard (tirage entre 0 et 1, donné par le controleur : randf()).
# Au-delà de DEMANDES_SANS_LASSITUDE demandes, les followers se lassent et en perdent.
# Renvoie {"gain": argent gagné, "perdu": followers perdus par lassitude}.
# La demande prend le tour du joueur : le controleur appelle ensuite finirTour(), comme pour jouerCarte.
func demanderArgent(tirage: float) -> Dictionary:
	if not peutDemanderArgent():
		return {"gain": 0, "perdu": 0}
	var gain := Equilibrage.gainDemandeArgent(totalFollowers(), positionCurseur(), tirage)
	argent += gain
	nbDemandes += 1
	var perdu := 0
	if nbDemandes > Equilibrage.DEMANDES_SANS_LASSITUDE:
		perdu = perdreParLassitude()
	return {"gain": gain, "perdu": perdu}

# Lassitude : chaque catégorie de followers perd PERTE_LASSITUDE. Renvoie les followers perdus.
func perdreParLassitude() -> int:
	var perdu := 0
	for i in range(5):
		var part := roundi(followersParOrientation[i] * Equilibrage.PERTE_LASSITUDE)
		followersParOrientation[i] -= part
		perdu += part
	return perdu
	

# Prix d'une carte du deck payant, selon sa rareté
func prixDe(uneCarte: StructureCarte) -> int:
	return Equilibrage.PRIX_PAR_RARETE[uneCarte.rarete]

# Le joueur peut acheter une carte s'il a assez d'argent et que la partie n'est pas finie
func peutAcheter(uneCarte: StructureCarte) -> bool:
	return not estTerminee() and argent >= prixDe(uneCarte)

# Achète une carte du deck payant et la joue (comme jouerCarte : ne termine pas le tour).
# tirage : nombre au hasard entre 0 et 1 pour le backlash (randf()), comme pour jouerCarte.
# Renvoie les followers perdus par backlash, ou -1 si l'achat est impossible (pas assez d'argent).
func acheterCarte(uneCarte: StructureCarte, tirage: float = 1.0) -> int:
	if not peutAcheter(uneCarte):
		return -1
	argent -= prixDe(uneCarte)
	return jouerCarte(uneCarte, tirage)


# Followers que rapporterait cette carte à l'audience actuelle (sans la jouer) :
# les followers de base, réduits si la carte est loin de l'orientation moyenne de l'audience.
func followersRapportes(uneCarte: StructureCarte) -> int:
	var total := Equilibrage.calculerFollowers(uneCarte.orientation, uneCarte.rarete)
	# Audience vide (premier tour) : pas d'écart, la carte rapporte tout
	if totalFollowers() == 0:
		return total
	var ecart := absf(uneCarte.orientation - orientationMoyenne())
	return int(total * Equilibrage.coefficientAudience(ecart))

# Followers rapportés par une carte (nom utilisé par le contrôleur)
func followersDeLaCarte(uneCarte: StructureCarte) -> int:
	return followersRapportes(uneCarte)
