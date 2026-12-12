extends Node2D

@export var Modèle : Script
@export var CarteTemplate : PackedScene 

func creerCarte(piocheGratuite: bool) -> StructureCarte :
	var x = Modèle.choixOrientation();
	var y = Modèle.choixRarete(piocheGratuite);
	return Modèle.creerCarte(x, y);
