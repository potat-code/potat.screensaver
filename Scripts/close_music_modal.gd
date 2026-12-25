extends "res://Scripts/dynamic_scale_oversample.gd"

@onready var music_help_modal: Panel = $"../../.."

func _on_pressed() -> void:
	music_help_modal.set_enabled(false)
