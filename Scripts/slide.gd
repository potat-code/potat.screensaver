extends Control

const GLOW_GRADIENT: Material = preload("uid://dhfere1dh3gbg")

var slides = []

const SLIDE_IMAGES = 5

var color1 = Color.from_hsv(0.772, 0.59, 1.0, 1.0)
var color2 = Color.from_hsv(0.0, 0.0, 0.3)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(SLIDE_IMAGES):
		var new_slide = ColorRect.new()
		new_slide.mouse_filter = Control.MOUSE_FILTER_IGNORE
		new_slide.color = color2.lerp(color1, float(i) / SLIDE_IMAGES)
		new_slide.anchor_left = 1
		new_slide.anchor_right = 2
		new_slide.anchor_bottom = 1
		new_slide.material = GLOW_GRADIENT
		add_child(new_slide)
		slides.append(new_slide)
	
	while true:
		for s in range(-1, 3, 2):
			for m in range(2):
				for slide in slides:
					var tween = create_tween()
					tween.set_parallel()
					
					tween.tween_property(
						slide, "anchor_left", m * s, 1
					).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
					tween.tween_property(
						slide, "anchor_right", m * s + 1, 1
					).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
					tween.play()
					await get_tree().create_timer(0.1).timeout
					
				await get_tree().create_timer(1).timeout
				slides.reverse()
				
			await get_tree().create_timer(1).timeout
