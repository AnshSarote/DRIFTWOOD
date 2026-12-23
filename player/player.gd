extends CharacterBody2D

@export var speed: float = 150.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var facing: Vector2 = Vector2.DOWN

func _physics_process(_delta: float) -> void:
	var direction = Input.get_vector("LEFT", "RIGHT", "UP", "DOWN")

	velocity = direction * speed

	if direction != Vector2.ZERO:
		facing = direction

	if abs(facing.x) > abs(facing.y):
		sprite.flip_h = facing.x < 0
		sprite.play("walk_right" if direction != Vector2.ZERO else "idle_right")

	elif facing.y < 0:
		sprite.flip_h = false
		sprite.play("walk_back" if direction != Vector2.ZERO else "idle_back")

	else:
		sprite.flip_h = false
		sprite.play("walk_front" if direction != Vector2.ZERO else "idle_front")

	move_and_slide()
