extends RefCounted
# Créée par GenerateurCartes, affichée par la Vue, lue par le Contrôleur et Partie.
# permet d'utiliser StructureCarte.new(nom, description, orientation, rarete) n'importe où dans le projet
class_name StructureCarte

# organisme qui finance une carte : AUCUN pour le deck gratuit, sinon la boutique d'origine
enum Organisme { AUCUN, CNC, SPONSORS }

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
	
	
	
	
