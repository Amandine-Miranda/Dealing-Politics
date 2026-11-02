extends RefCounted
# permet d'utiliser Carte.new(nom, description) n'importe où dans le projet
class_name StructureCarte

var nom: String
var description: String

func _init(p_nom: String, p_description: String) -> void:
	nom = p_nom
	description = p_description
