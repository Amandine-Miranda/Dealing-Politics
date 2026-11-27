extends Node


var playback:AudioStreamPlaybackPolyphonic
var player: AudioStreamPlayer


func _enter_tree() -> void:
	# Create an audio player
	player = AudioStreamPlayer.new()
	add_child(player)
	# insérer musique ici : player.stream = preload('res://')
	player.volume_db =  linear_to_db(1.0)
	player.autoplay = true
	player.play()

func change_volume(valeur: float):
	# Si volume_linear ne fonctionne pas, utilisez linear_to_db :
	player.volume_db = linear_to_db(valeur)
