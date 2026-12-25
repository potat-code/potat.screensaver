extends Panel

@onready var music_file_location: Button = $VBoxContainer/MusicFileLocation
@onready var confirmation_label: Label = $VBoxContainer/Footer/Confirmation

var tween: Tween
var enabled = false
func set_enabled(on: bool):
	if enabled == on: return
	enabled = on
	
	if tween and tween.is_running():
		tween.kill()
	
	tween = create_tween()
	tween.set_parallel()
	
	tween.tween_property(self, "modulate:a", 1 if on else 0, 0.25)
	tween.tween_property(self, "rotation_degrees", 0 if on else -20, 1.0 if on else 0.5).set_ease(
		Tween.EASE_OUT if on else Tween.EASE_IN
	).set_trans(
		Tween.TRANS_ELASTIC if on else Tween.TRANS_QUART
	)


func _ready():
	rotation_degrees = -20
	modulate.a = 0
	var game_name = ProjectSettings.get_setting("application/config/name")
	match OS.get_name():
		"Windows":
			var username = OS.get_environment("USERNAME")
			music_file_location.text = "C:/Users/%s/AppData/Roaming/Godot/app_userdata/%s/Save/Music" % [
				username, game_name
			]
		"macOS", "Linux", "FreeBSD", "NetBSD", "OpenBSD", "BSD":
			music_file_location.text = "~/.godot/app_userdata/%s" % game_name

var is_copied_text_open = false
func _on_music_file_location_pressed() -> void:
	DisplayServer.clipboard_set(music_file_location.text)
	if is_copied_text_open: return
	is_copied_text_open = true
	confirmation_label.modulate = Color(0.5, 1, 0.5)
	await get_tree().create_timer(2).timeout
	create_tween().tween_property(confirmation_label, "modulate:a", 0, 1).finished.connect(func():
		is_copied_text_open = false
	)


func _process(_delta: float) -> void:
	var window_size = DisplayServer.window_get_size()
	scale = Vector2.ONE * (window_size.x / 1152.0)
