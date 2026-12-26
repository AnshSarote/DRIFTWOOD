
extends TextureButton

func _ready() -> void:
	await get_tree().process_frame
	pivot_offset = size / 2.0
	for sig in [mouse_entered, focus_entered, button_up]:
		sig.connect(func(): create_tween().tween_property(self, "scale", Vector2(0.93, 0.93), 0.1))
	for sig in [mouse_exited, focus_exited]:
		sig.connect(func(): create_tween().tween_property(self, "scale", Vector2.ONE, 0.1))
	button_down.connect(func(): create_tween().tween_property(self, "scale", Vector2(0.85, 0.85), 0.1))
	
