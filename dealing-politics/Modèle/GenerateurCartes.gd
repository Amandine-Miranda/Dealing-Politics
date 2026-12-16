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

# Cartes des boutiques (CNC, Sponsors), rangées par orientation :
# donneesStores["CNC"]["-2"] donne la liste des offres d'extrême gauche du CNC.
var donneesStores: Dictionary = {}

# génère un nombre aléatoire
# utilisé dans les méthodes pour tirer la rareté et l'orientation
var generateurAleatoire := RandomNumberGenerator.new()

# _init() est le constructeur : appelé à chaque GenerateurCartes.new().
# On charge donc les deux fichiers une seule fois, dès la création du générateur.
func _init() -> void:
	cartesParOrientation = rangerParOrientation(lireJson(CHEMIN_CARTES))
	donneesStores = lireJson(CHEMIN_STORES)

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

# Tire une rareté (0 à 4) selon les poids définis dans Equilibrage (POIDS_RARETE)
func choixRarete() -> int:
	return generateurAleatoire.rand_weighted(Equilibrage.POIDS_RARETE)

# Tire une orientation (-2 à +2), chaque orientation a la même chance
func choixOrientation() -> int:
	return generateurAleatoire.randi_range(-2, 2)
	
# Crée une carte du deck gratuit : le nom et la description sont tirés au hasard
# parmi ceux de l'orientation demandée
func creerCarte(orientation: int, rarete: int) -> StructureCarte:
	assert(orientation >= -2 and orientation <= 2, "Orientation invalide : %d" % orientation)
	assert(rarete >= 0 and rarete < Equilibrage.POIDS_RARETE.size(), "Rareté invalide : %d" % rarete)
	# Les cartes de cette orientation (indice = orientation + 2)
	var liste: Array = cartesParOrientation[orientation + 2]
	assert(liste.size() > 0, "Aucune carte pour l'orientation %d" % orientation)
	var entree: Dictionary = liste.pick_random()
	return StructureCarte.new(entree["nom"], entree["description"], orientation, rarete)

# Tire une carte complète du deck gratuit (orientation et rareté au hasard)
func piocherUneCarte() -> StructureCarte:
	return creerCarte(choixOrientation(), choixRarete())
	
# Tire "nombre" cartes SANS REMISE dans des tableaux rangés par orientation (indice = orientation + 2).
# On travaille sur des copies : une carte tirée est retirée de la copie, elle ne peut donc pas ressortir.
# La boucle fait au plus "nombre" tours : on sait d'avance quand elle s'arrête.
# carteGardee : une carte à ne pas retirer (null s'il n'y en a pas).
func tirerSansRemise(listes: Array, nombre: int, poidsRarete: Array, organisme: StructureCarte.Organisme, carteGardee: StructureCarte = null) -> Array[StructureCarte]:
	# Copie des tableaux, sans la carte gardée (cartesParOrientation n'est jamais abîmé)
	var restantes: Array = []
	for liste in listes:
		var copie: Array = []
		for entree in liste:
			if carteGardee == null or entree["nom"] != carteGardee.nom:
				copie.append(entree)
		restantes.append(copie)

	var tirees: Array[StructureCarte] = []
	# Au plus "nombre" tours
	for _n in range(nombre):
		# Les orientations (indices 0 à 4) qui ont encore au moins une carte
		var possibles: Array[int] = []
		for k in range(restantes.size()):
			if restantes[k].size() > 0:
				possibles.append(k)
		# Plus aucune carte : on renvoie ce qu'on a, au lieu de bloquer le jeu
		if possibles.is_empty():
			break
		# On tire une orientation au hasard parmi celles qui restent, puis une carte dans cette orientation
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

# Vrai si une carte de la liste porte déjà ce nom
func contientNom(cartes: Array[StructureCarte], nom: String) -> bool:
	for uneCarte in cartes:
		if uneCarte.nom == nom:
			return true
	return false
	
# Crée un "nombre" de crates différentes pour une boutique.
# On tire d'abord une orientation de la boutique (CNC : gauche ou extrême gauche,
# Sponsors : droite ou extreme droite), puis une carte de cette orientation.
# Chaque carte porte l'organisme de la boutique.
func creerCartesStore(organisme: StructureCarte.Organisme, nombre: int) -> Array[StructureCarte]:
	assert(organisme != StructureCarte.Organisme.AUCUN, "AUCUN n'est pas une boutique")
	# Le nom de l'organisme dans le JSON est celui de l'enum : CNC → "CNC", SPONSORS → "SPONSORS"
	# organisme est un numéro (CNC = 1, SPONSORS = 2), mais dans StoreTest.json
	# les boutiques sont rangées sous leur nom : "CNC" et "SPONSORS".
	# find_key transforme le numéro en nom : 1 donne "CNC", 2 donne "SPONSORS".
	var nomStore: String = StructureCarte.Organisme.find_key(organisme)
	assert(donneesStores.has(nomStore), "Boutique inconnue : " + nomStore)
	var store: Dictionary = donneesStores[nomStore]

	# Les orientations de la boutique : toutes les clés sauf le commentaire (donc : "-2", "-1" pour le CNC)
	var cles: Array[String] = []
	for cle in store.keys():
		if not cle.begins_with("#"):
			cles.append(cle)

	var cartes: Array[StructureCarte] = []
	var essais := 0
	while cartes.size() < nombre:
		# Protection : arrête le jeu s'il n'y a pas assez de cartes différentes (sinon la boucle ne finirait jamais)
		essais += 1
		assert(essais < 1000, "Pas assez de cartes différentes dans la boutique " + nomStore)

		var cle: String = cles.pick_random() # une orientation de la boutique, au hasard
		var entree: Dictionary = store[cle].pick_random() # une carte de cette orientation, au hasard
		# on n'ajoute la carte que si son nom n'est pas déjà dans la liste (pas de doublon)
		if not contientNom(cartes, entree["nom"]):
			var rarete := generateurAleatoire.rand_weighted(Equilibrage.POIDS_RARETE_STORE)
			cartes.append(StructureCarte.new(entree["nom"], entree["description"], int(cle), rarete, organisme))
	return cartes
