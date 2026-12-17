extends Node3D

@export var max_rotation_degrees : float = 10.0
@export var lerp_speed : float = 10.0

var is_hovered : bool = false
var mouse_offset : Vector2 = Vector2.ZERO # Reçoit l'écart calculé par le menu
var chemin_bouton_sans_nombre : String = "../../grpBtnsCartes/btnCarte"

func _process(delta: float) -> void:
	var target_rotation_x : float = 0.0
	var target_rotation_y : float = 0.0
	var offset_y : float = 0.0
	var offset_x : float = 0.0
	var chemin_bouton = (chemin_bouton_sans_nombre + self.name.substr(self.name.length() - 1))
	
	if get_node(chemin_bouton).is_hovered():
		# On applique les rotations directement sur les axes 3D
		var mouse_pos = get_node(chemin_bouton).get_local_mouse_position()
		var center = get_node(chemin_bouton).size / 2.0
		target_rotation_y = (mouse_pos.y - center.y) / center.y * deg_to_rad(max_rotation_degrees)
		target_rotation_x = (mouse_pos.x - center.x) / center.x * deg_to_rad(max_rotation_degrees)
	
		offset_x = clampf(target_rotation_y, -2, 2)
		offset_y = clampf(target_rotation_x, -2, 2)
		
	# Lissage de la rotation en 3D
	rotation.y = lerp(rotation.y, offset_y, lerp_speed * delta)
	rotation.x = lerp(rotation.x, offset_x, lerp_speed * delta) 
