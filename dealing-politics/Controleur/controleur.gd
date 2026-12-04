extends Node2D

@export var Modèle : PackedScene
@export var CarteTemplate : PackedScene 

func creerCarte() :
	var random = RandomNumberGenerator.new()
	var x = random.randi() % 2 #0 ou 1, pour le bord politique
	var y = random.randi() % 5 #Entre 0 et 4, pour la rareté
	return Modèle.creerCarte(x, y);
