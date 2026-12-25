extends AudioStreamPlayer2D

@onready var volume: HSlider = $"../CanvasLayer/Jukebox/MusicSwitcher/Volume"
const SAVE_PATH = "user://Save/vol.float"

var next_debounce = -1

func _ready():
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file: return
	volume.value = file.get_float()

func _on_volume_value_changed(value: float) -> void:
	volume_db = linear_to_db(value)
	next_debounce = Time.get_ticks_msec() + 250


func _process(_delta):
	if next_debounce != -1 and Time.get_ticks_msec() > next_debounce:
		next_debounce = -1
		var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		file.store_float(volume.value)
