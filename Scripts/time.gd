extends HBoxContainer

@onready var label: InstancePlaceholder = $Label
var children = []
var is_ready = false

func _ready():
	for i in range(8):
		var new_label = label.create_instance()
		children.append(new_label)
	is_ready = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if not is_ready: return
	
	var time = Time.get_datetime_dict_from_system()
	var text = "%02d:%02d:%02d" % [time.hour, time.minute, time.second]
	
	var i = 0
	for character: String in text:
		children[i].text = character
		i += 1
	
	# Assume aspect ratio of font is 1:2
	var window_size = DisplayServer.window_get_size()
	size.y = min(window_size.x / 4 - 16, window_size.y * 0.4)
