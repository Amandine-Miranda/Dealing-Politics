extends Node

@export var Carte : PackedScene

func _ready() :
	var carte_instantiee = Carte.instantiate().constructeur("Rencontre abonné-e-s", "Tu fais un live IRL pour rencontrer tes abonné-e-s, signer des autographes, faire des photos, et répondre à leur questions.")
	carte_instantiee.position = Vector2(500, 200)
	add_child(carte_instantiee)
