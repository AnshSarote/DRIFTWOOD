extends CharacterBody2D

@export var speed: float = 150.0

var facing: Vector2 = Vector2.DOWN

func _physics_process(_delta: float) -> void:
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed

	if direction != Vector2.ZERO:
		facing = direction

	move_and_slide()
