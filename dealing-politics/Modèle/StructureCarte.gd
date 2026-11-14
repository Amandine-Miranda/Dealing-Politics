extends RefCounted
# Créée par GenerateurCartes, affichée par la Vue, lue par le Contrôleur et Partie.
# permet d'utiliser Carte.new(nom, description) n'importe où dans le projet
class_name StructureCarte

var nom: String
var description: String

# -2 extrême gauche, -1 gauche, 0 neutre, 1 droite, 2 extrême droite
var orientation: int

# 0 commun, 1 peu commun, 2 rare, 3 épique, 4 légendaire
var rarete: int

# total de followers rapportés quand on joue la carte (calculé selon la rareté et l'extrémisme)
# C'est ce nombre que la vue affiche.
var nbFollowers: int
 
# Comment ce total se répartit entre les 5 catégories de followers :
# [extrême gauche, gauche, neutre, droite, extrême droite]
# La somme des 5 nombres est toujours égale à nbFollowers.
var followersParOrientation: Array[int]
 
# "" pour une carte du deck gratuit, sinon l'organisme qui finance : "CNC" ou "Sponsors"
var organisme: String
 
func _init(cNom: String, cDescription: String, cOrientation: int, cRarete: int, cNbFollowers: int, cFollowersParOrientation: Array[int], cOrganisme: String = "") -> void:
	nom = cNom
	description = cDescription
	orientation = cOrientation
	rarete = cRarete
	nbFollowers = cNbFollowers
	followersParOrientation = cFollowersParOrientation
	organisme = cOrganisme

	
	
	
	
