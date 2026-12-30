class_name ItemPickup
extends Area2D

@export var item: ItemData
@export var amount: int = 1

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	if item:
		sprite.texture = item.icon

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("add_nearby_pickup"):
		body.add_nearby_pickup(self)

func _on_body_exited(body: Node2D) -> void:
	if body.has_method("remove_nearby_pickup"):
		body.remove_nearby_pickup(self)

func collect(inventory: Inventory) -> void:
	amount = inventory.add_item(item, amount)
	if amount == 0:
		queue_free()
