class_name InventoryUI
extends CanvasLayer

@export var slot_scene: PackedScene

@onready var window: Control = $Window
@onready var grid: GridContainer = %Grid

var inventory: Inventory

func _ready() -> void:
	window.hide()

func set_inventory(new_inventory: Inventory) -> void:
	if inventory:
		inventory.changed.disconnect(_refresh)
	inventory = new_inventory
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	for i in inventory.slots.size():
		grid.add_child(slot_scene.instantiate())
	inventory.changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	for i in inventory.slots.size():
		(grid.get_child(i) as SlotUI).show_stack(inventory.slots[i])

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("INVENTORY"):
		window.visible = not window.visible
