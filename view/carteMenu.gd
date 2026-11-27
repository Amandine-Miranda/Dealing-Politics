extends Node3D

@export var max_rotation_degrees : float = 10.0
@export var lerp_speed : float = 10.0

var is_hovered : bool = false
var mouse_offset : Vector2 = Vector2.ZERO # Reçoit l'écart calculé par le menu

func _process(delta: float) -> void:
	var target_rotation_x : float = 0.0
	var target_rotation_y : float = 0.0
	
	if is_hovered:
		# On applique les rotations directement sur les axes 3D
		target_rotation_y = mouse_offset.x * deg_to_rad(max_rotation_degrees) + (position.x * -1)
		target_rotation_x = -mouse_offset.y * deg_to_rad(max_rotation_degrees)
	
	# Lissage de la rotation en 3D
	rotation.y = lerp(rotation.y, target_rotation_y, lerp_speed * delta)
	rotation.x = lerp(rotation.x, target_rotation_x, lerp_speed * delta) 

# Fonctions publiques qui seront appelées par le SubViewportContainer
func update_hover(hovered: bool, offset: Vector2 = Vector2.ZERO) -> void:
	is_hovered = hovered
	mouse_offset = offset
