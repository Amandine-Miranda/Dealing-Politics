extends RefCounted
# pour pouvoir utiliser la classe où l'on souhaite, avec : GenerateurCartes.new()
class_name Carte

var nom: String
var description: String

func _init(p_nom: String, p_description: String) -> void:
	nom = p_nom
	description = p_description
