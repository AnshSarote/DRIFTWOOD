class_name DamageArea
extends Area2D

@export var damage: float = 10.0
@export var interval: float = 1.0 

var _cooldown: float = 0.0

func _physics_process(delta: float) -> void:
	_cooldown -= delta
	if _cooldown > 0.0:
		return

	for body in get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.take_damage(damage)
			_cooldown = interval
