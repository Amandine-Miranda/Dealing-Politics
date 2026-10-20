extends SubViewportContainer

# Glissez votre Node3D ici depuis l'inspecteur
@export var card_node_3d : Node3D 

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _process(_delta: float) -> void:
	if card_node_3d and has_focus() or get_global_rect().has_point(get_global_mouse_position()):
		var mouse_pos = get_local_mouse_position()
		var center = size / 2
		# Calcul de l'écart normalisé (-1.0 à 1.0)
		var offset_x = clamp((mouse_pos.x - center.x) / center.x, -1.0, 1.0)
		var offset_y = clamp((mouse_pos.y - center.y) / center.y, -1.0, 1.0)
		
		card_node_3d.update_hover(true, Vector2(offset_x, offset_y))

func _on_mouse_entered() -> void:
	pass # Géré dynamiquement dans le _process pour plus de précision

func _on_mouse_exited() -> void:
	if card_node_3d:
		card_node_3d.update_hover(false)
