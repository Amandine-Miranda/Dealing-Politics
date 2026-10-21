extends Node2D

@export var Modèle : PackedScene
@export var CarteTemplate : PackedScene 

func creerCarte() :
	return Modèle.creerCarte();
