extends AudioStreamPlayer2D

func _on_volume_value_changed(value: float) -> void:
	volume_db = linear_to_db(value)
