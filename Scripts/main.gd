extends Node2D

@onready var canvas_layer: CanvasLayer = $CanvasLayer

@export var slide: PackedScene
var has_exited = false

const SLIDE_IMAGES = 5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(SLIDE_IMAGES):
		var new_slide = slide.instantiate()
		new_slide.anchor_top = i * 1.0 / SLIDE_IMAGES
		new_slide.anchor_bottom = (i + 1) * 1.0 / SLIDE_IMAGES
		
		# add some padding incase of weird rounding errors
		new_slide.offset_top = -5
		new_slide.offset_bottom = 5
		
		canvas_layer.add_child(new_slide)
		await get_tree().create_timer(0.06).timeout

var is_fullscreen = true

func _process(_delta):
	if Input.is_action_just_pressed("quit"):
		if has_exited: return
		
		has_exited = true
		#var current_size = DisplayServer.window_get_size()
		#for i in range(10):
			#@warning_ignore("integer_division")
			#DisplayServer.window_set_max_size(current_size * (0.9 - i / 10))
			#await get_tree().create_timer(0.05).timeout
		#var tween = get_tree().create_tween()
		#tween.tween_property(
			#self,
			#"modulate",
			#Color(1, 1, 1, 0),
			#2
		#).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		#tween.play()
		#await tween.finished
		get_tree().quit()
	
	if Input.is_action_just_pressed("fullscreen"):
		is_fullscreen = not is_fullscreen
		var mode = DisplayServer.WINDOW_MODE_FULLSCREEN if is_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		DisplayServer.window_set_mode(mode)
