class_name ItemPickup
extends Area2D

@export var item: ItemData
@export var amount: int = 1

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	if item:
		sprite.texture = item.icon
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	var inventory := body.get("inventory") as Inventory
	if inventory == null:
		return
	amount = inventory.add_item(item, amount)
	if amount == 0:
		queue_free()
