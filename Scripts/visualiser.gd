extends Control

@onready var volume: HSlider = $"../MusicSwitcher/Volume"

const VU_COUNT = 24
const FREQ_MAX = 11050.0

var total_width := 1920
var total_height := 540
const HEIGHT_SCALE = 1.0
const MIN_DB = 60
const ANIMATION_SPEED = 0.1

var spectrum: AudioEffectSpectrumAnalyzerInstance
var heights: Array[float] = []

func _draw() -> void:
	var width: int = ceil(float(total_width) / VU_COUNT)
	for i in VU_COUNT:
		var height = heights[i]
		
		var origin_x = width * i
		var origin_y = -height + total_height
		var color = Color.from_hsv(float(VU_COUNT * 0.6 + i * 0.5) / VU_COUNT, 0.5, 0.6)
		draw_rect(Rect2(origin_x, origin_y, width, height), color)
		
		var line_width = 4.0
		draw_line(
			Vector2(origin_x, origin_y - line_width / 2), Vector2(origin_x + width, origin_y - line_width / 2),
			color.lerp(Color.WHITE, 0.9), line_width
		)

var last_volume = -1.0
func _process(_delta: float) -> void:
	var window_size = DisplayServer.window_get_size()
	total_width = window_size.x
	total_height = int(window_size.y / 2)
	
	var data: Array[float] = []
	var prev_hz := 0.0
	
	var current_volume = volume.value
	
	for i in range(1, VU_COUNT + 1):
		var hz := i * FREQ_MAX / VU_COUNT
		var magnitude := spectrum.get_magnitude_for_frequency_range(prev_hz, hz).length()
		magnitude /= current_volume
		
		var energy := clampf((MIN_DB + linear_to_db(magnitude)) / MIN_DB, 0, 1)
		var height := energy * total_height * HEIGHT_SCALE
		
		if height <= 10.0 or current_volume <= 0:
			var time = float(Time.get_ticks_msec()) * 0.01 + i * 0.5
			if volume.value <= 0:
				height = sin(time) * 50 + 50
			else:
				height = sin(time) * 10
			if last_volume > 0 and current_volume <= 0:
				height *= 3
			
			data.append(height)
			prev_hz = hz
			continue
		
		data.append(height)
		prev_hz = hz
	
	last_volume = current_volume
	
	for i in VU_COUNT:
		heights[i] = lerpf(heights[i], data[i], 1.0 if data[i] > heights[i] else ANIMATION_SPEED)

	# Sound plays back continuously, so the graph needs to be updated every frame.
	queue_redraw()


func _ready() -> void:
	spectrum = AudioServer.get_bus_effect_instance(1, 0)
	heights.resize(VU_COUNT)
	heights.fill(0.0)
