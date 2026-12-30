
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

	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.color = Color(0, 0, 0, 0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE

	message_timer = Timer.new()
	message_timer.one_shot = true
	message_timer.wait_time = message_duration
	message_timer.timeout.connect(_hide_message)
	add_child(message_timer)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		message.show()
		message_timer.start()

		if body.has_method("turn_around"):
			body.turn_around()

		play_boundary_fade()


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.boundary_blocked = false
		body.boundary_direction = Vector2.ZERO


func play_boundary_fade() -> void:
	if fade_tween and fade_tween.is_running():
		fade_tween.kill()

	fade.color.a = 0.0

	fade_tween = create_tween()
	fade_tween.tween_property(fade, "color:a", 0.85, 0.6)
	fade_tween.tween_property(fade, "color:a", 0.0, 1.2)

func _hide_message() -> void:
	message.hide()
