extends Node2D
class_name carte

#@export var Modèle : PackedScene
@export var Controleur : PackedScene
	
func _init(nom_ : String, descritpion_ : String) -> void : 
	self.get_node("Nom").text = nom_;
	self.get_node("Descritpion").text = descritpion_;
	
