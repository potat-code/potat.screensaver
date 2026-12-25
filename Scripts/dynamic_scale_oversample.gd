extends Control

var last_scale := Vector2.ZERO

func _ready() -> void:
	oversampling_with_scale = CanvasItem.OVERSAMPLING_WITH_SCALE_ENABLED

func _process(_delta: float) -> void:
	var current_scale := get_global_transform().get_scale()
	if current_scale.is_equal_approx(last_scale):
		return
	last_scale = current_scale
	# Force a recalculation
	oversampling_with_scale = CanvasItem.OVERSAMPLING_WITH_SCALE_DISABLED
	oversampling_with_scale = CanvasItem.OVERSAMPLING_WITH_SCALE_ENABLED
