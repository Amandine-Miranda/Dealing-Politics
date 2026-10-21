extends Node2D
class_name carte

var nom : String
var description : String
	
func constructeur(nom_ : String, descritpion_ : String) -> carte : 
	nom = nom_
	description = descritpion_
	return self

func _ready() -> void :
	self.get_node("Nom").text = nom
	self.get_node("Description").text = description
