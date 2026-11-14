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

# Poids par rareté d'une carte dans cet ordre : [commun, peu commun, rare, épique, légendaire]
var poidsRarete := PackedFloat32Array([60, 30, 8, 1.8, 0.2])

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

# Tire une rareté (0 à 4) selon les poids définis dans le tableau poidsRarete
func choixRarete() -> int:
	return generateurAleatoire.rand_weighted(poidsRarete)


# Tire une orientation (-2 à +2), chaque orientation a la même chance
func choixOrientation() -> int:
	return generateurAleatoire.randi_range(-2, 2)
