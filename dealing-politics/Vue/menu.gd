extends Control



func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://Vue/jeu.tscn") # Replace with function body.


func _on_options_pressed() -> void:
	get_tree().change_scene_to_file("res://Vue/options.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit() # Replace with function body.
