extends RefCounted
# pour pouvoir utiliser la classe où l'on souhaite, avec : GenerateurCartes.new()
class_name GenerateurCartes

# Fichiers qui contiennent les noms et les descriptions des cartes :
# le deck gratuit d'un côté, les boutiques (CNC et Sponsors) de l'autre
const CHEMIN_CARTES := "res://Modèle/Données/CartesTest.json"
const CHEMIN_STORES := "res://Modèle/Données/StoreTest.json"

# Cartes du deck gratuit : un tableau de 5 tableaux, un par orientation.
# Indice = orientation + 2 : cartesParOrientation[0] = extrême gauche, [2] = neutre, [4] = extrême droite.
# Chaque carte de ces tableaux a un "nom" et une "description" (lus dans le JSON).
var cartesParOrientation: Array = []

# Cartes des boutiques. Indice = StructureCarte.Organisme (AUCUN = 0, CNC = 1, SPONSORS = 2).
# Chaque case contient, comme le deck, un tableau de 5 tableaux (indice = orientation + 2).
# Les orientations que la boutique n'a pas restent vides. La case AUCUN reste vide aussi.
var cartesStores: Array = [[], [], []]

# génère un nombre aléatoire
# utilisé dans les méthodes pour tirer la rareté et l'orientation
var generateurAleatoire := RandomNumberGenerator.new()

# _init() est le constructeur : appelé à chaque GenerateurCartes.new().
# On charge donc les deux fichiers une seule fois, dès la création du générateur.
func _init() -> void:
	cartesParOrientation = rangerParOrientation(lireJson(CHEMIN_CARTES))
	chargerStores()

# Lit un fichier JSON et renvoie son contenu sous forme de Dictionary.
func lireJson(chemin: String) -> Dictionary:
	# Ouvre le fichier en lecture. Si le chemin est faux, fichier vaut null.
	var fichier := FileAccess.open(chemin, FileAccess.READ)
	# Test pour savoir si le fichier n'a pas pu etre ouvert
	assert(fichier != null, "Impossible d'ouvrir " + chemin)

	# Transforme le texte du fichier en Dictionary.
	# Si le JSON contient une erreur (virgule oubliée...), parse_string renvoie null.
	var contenu = JSON.parse_string(fichier.get_as_text())
	# Arrête le jeu si le contenu n'est pas un dictionnaire : le JSON est invalide !
	assert(contenu is Dictionary, "Le fichier " + chemin + " n'est pas un JSON valide")

	return contenu

# Dans le JSON, les cartes sont rangées sous des clés texte : "-2", "-1", "0", "1", "2".
# On les range UNE SEULE FOIS dans un tableau de 5 tableaux (indice = orientation + 2).
# Une orientation absente du JSON donne un tableau vide.
func rangerParOrientation(donnees: Dictionary) -> Array:
	var listes: Array = []
	for orientation in range(-2, 3):
		# get(clé, []) renvoie un tableau vide si la clé n'existe pas
		listes.append(donnees.get(str(orientation), []))
	return listes
	
# Copie les tableaux d'orientations, sans la carte gardée (null s'il n'y en a pas).
# cartesParOrientation n'est donc jamais abîmé par un tirage.
func copierSansCarte(listes: Array, carteGardee: StructureCarte) -> Array:
	var copies: Array = []
	for liste in listes:
		var copie: Array = []
		for entree in liste:
			if carteGardee == null or entree["nom"] != carteGardee.nom:
				copie.append(entree)
		copies.append(copie)
	return copies

# Indices (0 à 4) des orientations qui ont encore au moins une carte
func orientationsNonVides(listes: Array) -> Array[int]:
	var indices: Array[int] = []
	for k in range(listes.size()):
		if listes[k].size() > 0:
			indices.append(k)
	return indices

# Tire "nombre" cartes SANS REMISE : une carte tirée est retirée de la copie, elle ne peut pas ressortir.
# La boucle fait au plus "nombre" tours : on sait d'avance quand elle s'arrête.
func tirerSansRemise(listes: Array, nombre: int, poidsRarete: Array, organisme: StructureCarte.Organisme, carteGardee: StructureCarte = null) -> Array[StructureCarte]:
	var restantes := copierSansCarte(listes, carteGardee)
	var tirees: Array[StructureCarte] = []
	for _n in range(nombre):
		var possibles := orientationsNonVides(restantes)
		# Plus aucune carte : on renvoie ce qu'on a, au lieu de bloquer le jeu
		if possibles.is_empty():
			break
		# On tire une orientation parmi celles qui restent, puis une carte dedans
		var indiceOrientation: int = possibles[generateurAleatoire.randi_range(0, possibles.size() - 1)]
		var indiceCarte := generateurAleatoire.randi_range(0, restantes[indiceOrientation].size() - 1)
		# pop_at renvoie la carte ET la retire du tableau : c'est le "sans remise"
		var entree: Dictionary = restantes[indiceOrientation].pop_at(indiceCarte)
		var rarete := generateurAleatoire.rand_weighted(poidsRarete)
		# indiceOrientation - 2 : on revient à l'orientation (-2 à 2)
		tirees.append(StructureCarte.new(entree["nom"], entree["description"], indiceOrientation - 2, rarete, organisme))
	return tirees

# Tire un "nombre" de cartes différentes du deck gratuit, et différentes de la carte gardée s'il y en a une
# (pour ne jamais avoir deux fois la même carte dans la main du joueur)
func piocherCartes(nombre: int, carteGardee: StructureCarte = null) -> Array[StructureCarte]:
	return tirerSansRemise(cartesParOrientation, nombre, Equilibrage.POIDS_RARETE, StructureCarte.Organisme.AUCUN, carteGardee)

# Lit StoreTest.json une seule fois et range les cartes de chaque boutique par orientation.
# C'est le seul endroit où l'on utilise les noms de boutique du JSON ("CNC", "SPONSORS").
func chargerStores() -> void:
	var donneesStores := lireJson(CHEMIN_STORES)
	for organisme in [StructureCarte.Organisme.CNC, StructureCarte.Organisme.SPONSORS]:
		# find_key transforme le numéro de l'enum en nom : 1 donne "CNC", 2 donne "SPONSORS"
		var nomStore: String = StructureCarte.Organisme.find_key(organisme)
		assert(donneesStores.has(nomStore), "Boutique inconnue : " + nomStore)
		cartesStores[organisme] = rangerParOrientation(donneesStores[nomStore])

# Crée "nombre" offres différentes pour une boutique : même tirage sans remise que le deck.
# Chaque carte porte l'organisme de la boutique.
func creerCartesStore(organisme: StructureCarte.Organisme, nombre: int) -> Array[StructureCarte]:
	assert(organisme != StructureCarte.Organisme.AUCUN, "AUCUN n'est pas une boutique")
	return tirerSansRemise(cartesStores[organisme], nombre, Equilibrage.POIDS_RARETE_STORE, organisme)


func piocherCarteLegendaireMenu() -> StructureCarte:
	var orientations := [-2, -1, 1, 2]

	var orientation: int = orientations[
		generateurAleatoire.randi_range(0, orientations.size() - 1)
	]

	var cartes: Array = cartesParOrientation[orientation + 2]

	if cartes.is_empty():
		push_warning("Aucune carte disponible pour cette orientation.")
		return null

	var indice := generateurAleatoire.randi_range(0, cartes.size() - 1)
	var entree: Dictionary = cartes[indice]

	return StructureCarte.new(
		entree["nom"],
		entree["description"],
		orientation,
		StructureCarte.Rarete.LEGENDAIRE
	)
