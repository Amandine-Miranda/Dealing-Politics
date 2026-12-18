class_name ControleurPartie
extends RefCounted

# Contrôleur gérant le cycle de jeu et reliant le modèle et le générateur de cartes.

# Instances uniques du modèle et du générateur
var partie: Partie
var generateur: GenerateurCartes

# Main de cartes actuelle du joueur pour le tour en cours
var mainCartes: Array[StructureCarte] = []

# Mémorisation des offres des boutiques pour le tour en cours (organisme -> Array[StructureCarte])
var offresBoutiques: Dictionary = {}

# Événements / Signaux pour notifier les changements vers la vue
signal mainChangee(nouvelleMain: Array[StructureCarte])
signal tourTermine()
signal partieTerminee()
signal boutiqueOuverte(organisme: StructureCarte.Organisme, offres: Array[StructureCarte])


func _init() -> void:
	# Initialisation unique du modèle et du générateur au démarrage
	generateur = GenerateurCartes.new()
	partie = Partie.new()
	commencerNouveauTour()


# Débute un nouveau tour en tirant une nouvelle main de cartes et réinitialisant les boutiques
func commencerNouveauTour() -> void:
	if partie.estTerminee():
		return
	offresBoutiques.clear()
	mainCartes = generateur.piocherCartes(Equilibrage.TAILLE_MAIN)
	mainChangee.emit(mainCartes)


# Joue une carte choisie par le joueur, puis termine le tour
func jouerCarte(uneCarte: StructureCarte) -> void:
	if partie.estTerminee():
		return
	partie.jouerCarte(uneCarte, randf())
	finirTour()


# Le joueur choisit de passer son tour sans jouer de carte
func passerTour() -> void:
	if partie.estTerminee():
		return
	finirTour()


# Ouvre une boutique si elle est débloquée et génère les offres une seule fois par tour
func ouvrirBoutique(organisme: StructureCarte.Organisme) -> Array[StructureCarte]:
	# Les offres sont générées même si la boutique est fermée par les backlashs :
	# la vue doit pouvoir les afficher derrière le panneau boutiqueFerme.
	if not partie.storesDebloques():
		return []

	# Génération des offres une seule fois par boutique pour le tour en cours
	if not offresBoutiques.has(organisme):
		var nouvellesOffres: Array[StructureCarte] = generateur.creerCartesStore(organisme, Equilibrage.NB_OFFRES_STORE)
		offresBoutiques[organisme] = nouvellesOffres

	var offres: Array[StructureCarte] = offresBoutiques[organisme]
	boutiqueOuverte.emit(organisme, offres)
	return offres


# Choix d'une offre dans une boutique : applique la carte puis termine le tour
func choisirOffreBoutique(offre: StructureCarte) -> void:
	if partie.estTerminee():
		return
	partie.jouerCarte(offre, randf())
	finirTour()


# Fermeture de la boutique (bouton Retour) : aucune modification du modèle ni fin de tour
func fermerBoutique() -> void:
	pass


# Clôture le tour actuel et prépare le suivant ou termine la partie
func finirTour() -> void:
	if partie.estTerminee():
		return

	partie.finirTour()
	offresBoutiques.clear()
	tourTermine.emit()

	if partie.estTerminee():
		mainCartes.clear()
		partieTerminee.emit()
	else:
		commencerNouveauTour()


# =====================
# Interface pour la Vue 
# =====================

# Renvoie la main de cartes active du tour en cours
func obtenirMain() -> Array[StructureCarte]:
	return mainCartes


# Renvoie le total de followers acquis
func obtenirTotalFollowers() -> int:
	return partie.totalFollowers()


# Renvoie le nombre de followers d'une orientation précise (-2 à +2)
func obtenirFollowersDe(orientation: int) -> int:
	return partie.followersDe(orientation)

# Renvoie la part d'une orientation (-2 à +2) dans le total des followers, en pourcentage (0.0 à 100.0)
func obtenirPourcentageDe(orientation: int) -> float:
	return partie.pourcentageDe(orientation)

# Renvoie l'orientation moyenne pondérée (entre 0.0 et 100.0, 50.0 étant neutre) pour le curseur
func obtenirOrientationMoyenne() -> float:
	return (partie.positionCurseur() + 1.0) * 50.0


# Renvoie le numéro du tour en cours (ne pas appeler si la partie est terminée)
func obtenirNumeroTour() -> int:
	#assert(not partie.estTerminee(), "Impossible de demander le numéro de tour : la partie est terminée !")
	return partie.numeroTour()


# Renvoie le nombre de followers rapporté par une carte donnée
func obtenirFollowersDeLaCarte(uneCarte: StructureCarte) -> int:
	return partie.followersRapportes(uneCarte)


# Indique si les boutiques sont débloquées
func storesDebloques() -> bool:
	return partie.storesDebloques()


# Indique si la partie est terminée
func partieEstTerminee() -> bool:
	return partie.estTerminee()


# Renvoie le nombre de backlashs subis depuis le début de la partie
func obtenirNbBacklashs() -> int:
	return partie.nbBacklashs


# Renvoie le risque de backlash d'une carte (entre 0.0 et 1.0), pour l'afficher au joueur
func obtenirRisqueBacklash(uneCarte: StructureCarte) -> float:
	return partie.risqueBacklash(uneCarte)


# Indique si une boutique est utilisable : débloquée et pas fermée par des backlashs
func storeDisponible(organisme: StructureCarte.Organisme) -> bool:
	return partie.storeDisponible(organisme)

# Voix estimées à l'élection (pour l'écran de fin)
func obtenirVoixEstimees() -> int:
	return partie.voixEstimees()

# Cohérence de la partie, de 0.0 à 1.0 : part des cartes jouées proches de l'audience
func obtenirCoherence() -> float:
	return partie.coherence()

# Part des followers aux deux extrêmes, en pourcentage (0.0 à 100.0)
func obtenirPartExtreme() -> float:
	return partie.partExtreme()

# Followers perdus à cause des backlashs pendant la partie
func obtenirFollowersPerdus() -> int:
	return partie.followersPerdus

# Nombre de boutiques fermées par des backlashs
func obtenirNbStoresFermes() -> int:
	return partie.nbStoresFermes()

# Phrase qui résume la partie
func obtenirVerdict() -> String:
	return partie.verdict()
