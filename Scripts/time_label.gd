extends Label

var last_text = ""
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	custom_minimum_size.x = size.y / 2
	if text != last_text:
		last_text = text
		
		var tween = create_tween()
		tween.tween_property(
			self, "scale:y", 1.1, 0
		).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		tween.tween_property(
			self, "scale:y", 1, 0.9
		).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
