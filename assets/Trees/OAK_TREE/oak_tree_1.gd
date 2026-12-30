extends StaticBody2D


@export var max_health: int = 3
@export var shake_strength: float = 2.0
@export var hit_flash: bool = true
@export var drop_scene: PackedScene
@export var drops: Array[DropEntry] = []

@onready var sprite: Sprite2D = $OakTree2
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var health: int
var is_cut: bool = false
var _original_pos: Vector2
var _shake_tween: Tween
var _flash_tween: Tween

func _ready() -> void:
	health = max_health
	_original_pos = sprite.position

func hit(damage: int = 1) -> void:
	if is_cut:
		return

	health -= damage
	shake()

	if health <= 0:
		chop_down()

func shake() -> void:
	# Stop any shake still running so rapid chops don't drift the sprite
	if _shake_tween and _shake_tween.is_running():
		_shake_tween.kill()

	sprite.position = _original_pos
	_shake_tween = create_tween()

	# Quick left-right pixel wobble that snaps back to the exact starting pixel
	_shake_tween.tween_property(sprite, "position:x", _original_pos.x + shake_strength, 0.04)
	_shake_tween.tween_property(sprite, "position:x", _original_pos.x - shake_strength, 0.04)
	_shake_tween.tween_property(sprite, "position:x", _original_pos.x + (shake_strength * 0.5), 0.04)
	_shake_tween.tween_property(sprite, "position:x", _original_pos.x, 0.04)

	# Separate tween so the flash runs at the same time as the wobble
	if hit_flash:
		if _flash_tween and _flash_tween.is_running():
			_flash_tween.kill()
		sprite.modulate = Color(1.6, 1.6, 1.6)
		_flash_tween = create_tween()
		_flash_tween.tween_property(sprite, "modulate", Color.WHITE, 0.16)

func chop_down() -> void:
	is_cut = true
	# Disable trunk collision right away so the player can walk past
	collision_shape.set_deferred("disabled", true)

	if _shake_tween and _shake_tween.is_running():
		await _shake_tween.finished
	if _flash_tween and _flash_tween.is_running():
		_flash_tween.kill()

	var fall_tween := create_tween()
	fall_tween.set_parallel(true)
	fall_tween.tween_property(sprite, "rotation", deg_to_rad(90.0), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall_tween.tween_property(sprite, "modulate:a", 0.0, 0.35)
	await fall_tween.finished

	if drop_scene:
		for entry in drops:
			if entry == null or entry.item == null:
				continue
			if entry.chance <= 0.0 or randf() > entry.chance:
				continue

			var pickup := drop_scene.instantiate() as ItemPickup
			pickup.item = entry.item
			pickup.amount = entry.amount
			get_parent().add_child(pickup)

			var offset := Vector2(randf_range(-14.0, 14.0), randf_range(-10.0, 10.0))
			pickup.global_position = collision_shape.global_position + offset
			
	queue_free()
