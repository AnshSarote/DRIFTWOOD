class_name RespawnArea
extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("set_respawn_point"):
			body.set_respawn_point(global_position + Vector2(0, 20))
