extends VBoxContainer

var estCache: bool = false

var _tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func slide() -> void:
	if(estCache):
		estCache = false
		visible = true
		if _tween:
			_tween.kill()
		_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_property(self, "position:y", get_viewport_rect().size.y+200, 0.75)
	else:
		estCache = true
		if _tween:
			_tween.kill()
		_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_tween.tween_property(self, "position:y", 235, 0.5)
		_tween.finished.connect(func():
			if position.y >= 1080 - 0.1:
				visible = false
		, CONNECT_ONE_SHOT)
	
