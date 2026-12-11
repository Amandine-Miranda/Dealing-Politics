extends SubViewportContainer

# Glissez vos Node3D ici depuis l'inspecteur (ou laissez vide pour utiliser ceux par défaut)
@export var card_node_3d: Array[Node3D]

func _ready() -> void:
	# Ne remplit le tableau que s'il n'a pas déjà été configuré dans l'inspecteur
	if card_node_3d.is_empty():
		card_node_3d = [
			$fenetre3DCartes/Carte1,
			$fenetre3DCartes/Carte2,
			$fenetre3DCartes/Carte3,
			$fenetre3DCartes/Carte4
		]

func _process(_delta: float) -> void:
	# Sécurité : on vérifie qu'il y a des cartes et que la taille du contrôle est valide
	if card_node_3d.is_empty() or size.x == 0 or size.y == 0:
		return

	var is_hovered_or_focused := has_focus() or get_global_rect().has_point(get_global_mouse_position())

	if is_hovered_or_focused:
		var mouse_pos := get_local_mouse_position()
		var center := size / 2.0
		
		# Calcul de l'écart normalisé (-1.0 à 1.0)
		var offset_x := clampf((mouse_pos.x - center.x) / center.x, -1.0, 1.0)
		var offset_y := clampf((mouse_pos.y - center.y) / center.y, -1.0, 1.0)
		
		for carte in card_node_3d:
			if is_instance_valid(carte):
				carte.update_hover(true, Vector2(offset_x, offset_y))
	else:
		# Gère la sortie de survol et la perte de focus au même endroit
		for carte in card_node_3d:
			if is_instance_valid(carte):
				carte.update_hover(false)
