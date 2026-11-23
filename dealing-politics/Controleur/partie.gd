class_name Partie
extends RefCounted

# Représente l'état d'une partie en cours

# Quantité d'argent possédée par le joueur
var argent: int = 0

# Nombre d'abonnés ou sympathisants acquis
var nombreFollowers: int = 0

# Niveau de cohérence politique/idéologique du joueur
var coherence: int = 0

# Orientation politique du joueur (valeur comprise entre 0 et 100)
var orientationPolitique: int = 50


func _init(argentInitial: int = 0, followersInitiaux: int = 0, coherenceInitiale: int = 0, orientationInitiale: int = 50) -> void:
	# Initialisation des attributs de la partie
	argent = argentInitial
	nombreFollowers = followersInitiaux
	coherence = coherenceInitiale
	orientationPolitique = clamp(orientationInitiale, 0, 100)
