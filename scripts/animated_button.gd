class_name AnimatedButton
extends Button

var tween: Tween


func _ready() -> void:
	offset_transform_enabled = true
	pivot_offset_ratio = Vector2(0.5, 0.5)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)
	visibility_changed.connect(_on_visibility_changed)


func _on_mouse_entered() -> void:
	if not disabled:
		_animate_scale(Vector2.ONE * 1.05)


func _on_mouse_exited() -> void:
	_animate_scale(Vector2.ONE)


func _on_button_down() -> void:
	if not disabled:
		_animate_scale(Vector2.ONE * 0.96)


func _on_button_up() -> void:
	if is_hovered() and not disabled:
		_animate_scale(Vector2.ONE * 1.05)
	else:
		_animate_scale(Vector2.ONE)


func _on_visibility_changed() -> void:
	if not is_visible_in_tree():
		if tween and tween.is_valid():
			tween.kill()

		offset_transform_scale = Vector2.ONE


func _animate_scale(target: Vector2) -> void:
	if tween and tween.is_valid():
		tween.kill()

	tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)

	tween.tween_property(
		self,
		"offset_transform_scale",
		target,
		0.15
	)
