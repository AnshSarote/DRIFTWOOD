
extends Area2D

@export var boundary_message := "It's not time to explore the ocean yet!"
@export var message_duration := 2.0

@onready var message: Label = $CanvasLayer/Message
@onready var fade: ColorRect = $CanvasLayer/Fade

var message_timer: Timer
var fade_tween: Tween


func _ready() -> void:
	message.text = boundary_message
	message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message.add_theme_font_size_override("font_size", 22)
	message.hide()

	fade.color = Color.BLACK
	fade.hide()

	message_timer = Timer.new()
	message_timer.one_shot = true
	message_timer.wait_time = message_duration
	message_timer.timeout.connect(_hide_message)
	add_child(message_timer)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	if body.has_method("block_at_boundary"):
		body.block_at_boundary()

	message.show()
	message_timer.start()

	play_boundary_fade(body)


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.boundary_blocked = false
		body.boundary_direction = Vector2.ZERO


func play_boundary_fade(body: Node2D) -> void:
	if fade_tween and fade_tween.is_running():
		fade_tween.kill()

	fade.show()
	fade.color.a = 0.0

	fade_tween = create_tween()

	# Fade to black
	fade_tween.tween_property(fade, "color:a", 0.85, 0.6)

	# Turn player after screen becomes dark
	fade_tween.tween_callback(func():
		if is_instance_valid(body) and body.has_method("turn_around"):
			body.turn_around()
	)

	# Fade back to normal
	fade_tween.tween_property(fade, "color:a", 0.0, 1.2)

	fade_tween.tween_callback(fade.hide)


func _hide_message() -> void:
	message.hide()
