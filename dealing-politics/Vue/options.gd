extends Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var fullscreen = $Options/WindowMode/HBoxContainer/fullscreenchkbox
	var windowed = $Options/WindowMode/HBoxContainer/windowedchkbox
	if(get_window().size == Vector2i(1920,1080)):
		fullscreen.button_pressed = false;
		windowed.button_pressed = true;
	else:
		fullscreen.button_pressed = true;
		windowed.button_pressed = false;
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var fullscreen = $Options/WindowMode/HBoxContainer/fullscreenchkbox
	var windowed = $Options/WindowMode/HBoxContainer/windowedchkbox
	if((fullscreen.button_pressed == false && windowed.button_pressed == false) || (fullscreen.button_pressed == true && windowed.button_pressed == true)):
		if(get_window().size == Vector2i(1920,1080)):
			fullscreen.button_pressed = false;
			windowed.button_pressed = true;
		else:
			fullscreen.button_pressed = true;
			windowed.button_pressed = false;


func _on_fullscreenchkbox_pressed() -> void:
	var fullscreen = $Options/WindowMode/HBoxContainer/fullscreenchkbox
	var windowed = $Options/WindowMode/HBoxContainer/windowedchkbox
	get_window().mode = Window.MODE_FULLSCREEN
	fullscreen.button_pressed = true
	windowed.button_pressed = false


func _on_windowedchkbox_pressed() -> void:
	var fullscreen = $Options/WindowMode/HBoxContainer/fullscreenchkbox
	var windowed = $Options/WindowMode/HBoxContainer/windowedchkbox
	get_window().mode = Window.MODE_WINDOWED
	get_window().size = Vector2i(1680, 1200)
	get_window().move_to_center()
	fullscreen.button_pressed = false
	windowed.button_pressed = true


func _on_return_to_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Vue/menu.scn")


func _on_master_value_changed(value: float) -> void:
	var value_amount = $Options/AudioOptions/Master/HSlider.value
	MusicController.change_volume(value_amount)
	Vfxplayer.change_volume(value_amount)
	$Options/AudioOptions/Music/HSlider.value = value_amount
	$Options/AudioOptions/VFX/HSlider.value = value_amount


func _on_music_value_changed(value: float) -> void:
	var value_amount = $Options/AudioOptions/Music/HSlider.value
	MusicController.change_volume(value_amount)

func _on_vfx_value_changed(value: float) -> void:
	var value_amount = $Options/AudioOptions/VFX/HSlider.value
	Vfxplayer.change_volume(value_amount)
