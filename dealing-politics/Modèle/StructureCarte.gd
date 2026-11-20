extends RefCounted
# Créée par GenerateurCartes, affichée par la Vue, lue par le Contrôleur et Partie.
# permet d'utiliser StructureCarte.new(nom, description, orientation, rarete) n'importe où dans le projet
class_name StructureCarte

# Organisme qui finance une carte : AUCUN pour le deck gratuit, sinon la boutique d'origine.
# Godot attribue un nombre au noms dans l'ordre : AUCUN= 0, CNC = 1,SPONSORS = 2
# On écrit donc StructureCarte.Organisme.CNC au lieu de 1 : plus lisible, et pas d'erreur de chiffre
enum Organisme { AUCUN, CNC, SPONSORS }

# Noms des orientations, pour que le controleur n'écrive jamais -2, -1, 0, 1, 2
# les nombres sont écrits à la main : ce sont les mêmes que les clés du JSON et que orientation + 2 dans Partie
enum Orientation { EXTREME_GAUCHE = -2, GAUCHE = -1, NEUTRE = 0, DROITE = 1, EXTREME_DROITE = 2 }

var nom: String
var description: String

# -2 extrême gauche, -1 gauche, 0 neutre, 1 droite, 2 extrême droite
var orientation: int

# 0 commun, 1 peu commun, 2 rare, 3 épique, 4 légendaire
var rarete: int
 
# AUCUN pour une carte du deck gratuit, sinon l'organisme qui finance : CNC ou SPONSORS
var organisme: Organisme
 
func _init(cNom: String, cDescription: String, cOrientation: int, cRarete: int, cOrganisme: Organisme = Organisme.AUCUN) -> void:
	nom = cNom
	description = cDescription
	orientation = cOrientation
	rarete = cRarete
	organisme = cOrganisme
	
	
	
	
