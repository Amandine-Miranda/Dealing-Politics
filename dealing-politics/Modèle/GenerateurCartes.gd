extends RefCounted
# pour pouvoir utiliser la classe où l'on souhaite, avec : GenerateurCartes.new()
class_name GenerateurCartes

# Fichiers qui contiennent les noms et les descriptions des cartes :
# le deck gratuit d'un côté, les boutiques (CNC et Sponsors) de l'autre
const CHEMIN_CARTES := "res://Modèle/Données/CartesTest.json"
const CHEMIN_STORES := "res://Modèle/Données/StoreTest.json"

# Cartes du deck gratuit, rangées par orientation. On y accède par étapes, comme des tiroirs :
# donneesCartes["-2"] donne la liste des cartes d'extrême gauche,
# et chaque carte de cette liste a un "nom" et une "description".
var donneesCartes: Dictionary = {}

# Cartes des boutiques (CNC, Sponsors), rangées par orientation :
# donneesStores["CNC"]["-2"] donne la liste des offres d'extrême gauche du CNC.
var donneesStores: Dictionary = {}

# génère un nombre aléatoire
# utilisé dans les méthodes pour tirer la rareté et l'orientation
var generateurAleatoire := RandomNumberGenerator.new()

# _init() est le constructeur : appelé à chaque GenerateurCartes.new().
# On charge donc les deux fichiers une seule fois, dès la création du générateur.
func _init() -> void:
	donneesCartes = lireJson(CHEMIN_CARTES)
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
	# Dans le JSON, les cartes sont rangées sous les clés "-2", "-1", "0", "1" et "2"
	# (une clé JSON est toujours un texte, d'où le str())
	var liste: Array = donneesCartes[str(orientation)]
	assert(liste.size() > 0, "Aucune carte pour l'orientation %d" % orientation)
	var entree: Dictionary = liste.pick_random()
	return StructureCarte.new(entree["nom"], entree["description"], orientation, rarete)

# Tire une carte complète du deck gratuit (orientation et rareté au hasard)
func piocherUneCarte() -> StructureCarte:
	return creerCarte(choixOrientation(), choixRarete())
	
# Tire un "nombre" de cartes différentes, qui ne sont pas déjà dans "dejaEnMain"
# (pour ne jamais avoir deux fois la même carte dans la main du joueur)
func piocherCartes(nombre: int, dejaEnMain: Array[StructureCarte] = []) -> Array[StructureCarte]:
	var nouvelles: Array[StructureCarte] = []
	while nouvelles.size() < nombre:
		var uneCarte := piocherUneCarte()
		if not contientNom(nouvelles, uneCarte.nom) and not contientNom(dejaEnMain, uneCarte.nom):
			nouvelles.append(uneCarte)
	return nouvelles

# Vrai si une carte de la liste porte déjà ce nom
func contientNom(cartes: Array[StructureCarte], nom: String) -> bool:
	for uneCarte in cartes:
		if uneCarte.nom == nom:
			return true
	return false

# Renvoie les noms des boutiques du fichier JSON : "CNC" et "Sponsors".
# (la clé "#commentaire" n'est pas une boutique, on l'ignore)
func nomsStores() -> Array[String]:
	# Liste vide qui contiendra les noms
	var noms: Array[String] = []
	# .keys() donne toutes les clés du dictionnaire : "#commentaire", "CNC", "Sponsors"
	for cle in donneesStores.keys():
		# begins_with("#") : la clé commence par "#" → c'est le commentaire, on la saute
		if not cle.begins_with("#"):
			noms.append(cle)
	return noms
	
# Crée un "nombre" de crates différentes pour une boutique.
# On tire d'abord une orientation de la boutique (CNC : gauche ou extrême gauche,
# Sponsors : droite ou extreme droite), puis une carte de cette orientation.
# Chaque carte porte le nom de la boutique dans "organisme".
func creerCartesStore(nomStore: String, nombre: int) -> Array[StructureCarte]:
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
			cartes.append(StructureCarte.new(entree["nom"], entree["description"], int(cle), rarete, nomStore))
	return cartes
