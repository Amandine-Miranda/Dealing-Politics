extends Node


var playback:AudioStreamPlaybackPolyphonic
var player: AudioStreamPlayer


func _enter_tree() -> void:
	# Create an audio player
	player = AudioStreamPlayer.new()
	add_child(player)

	# Create a polyphonic stream so we can play sounds directly from it
	var stream = AudioStreamPolyphonic.new()
	stream.polyphony = 32
	player.stream = stream
	player.volume_db = 1
	player.play()
	# Get the polyphonic playback stream to play sounds
	playback = player.get_stream_playback()

	#get_tree().node_added.connect(_on_node_added)


#func _on_node_added(node:Node) -> void:
	#if node is Button:
		# If the added node is a button we connect to its mouse_entered and pressed signals
		# and play a sound
		#node.pressed.connect(_play_pressed)


#func _play_pressed() -> void:
	# ajouter vfx bouton appuyé ici playback.play_stream(preload('res://'), 0, 0, randf_range(0.9, 1.1))
	
	
func change_volume(valeur: float):
	# Si volume_linear ne fonctionne pas, utilisez linear_to_db :
	player.volume_db = linear_to_db(valeur)+1
