extends Node2D
class_name carte

#@export var Modèle : PackedScene
@export var Controleur : PackedScene

var nom : String
var description : String
	
func constructeur(nom_ : String, descritpion_ : String) -> carte : 
	nom = nom_
	description = descritpion_
	return self

func _ready() -> void :
	var CarteData = Controleur.creerCarte();
	self.get_node("Nom").text = CarteData.nom;
	self.get_node("Descritpion").text = CarteData.desc;
