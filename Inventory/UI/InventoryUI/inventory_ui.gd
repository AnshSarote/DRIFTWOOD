
class_name InventoryUI
extends CanvasLayer

signal hotbar_item_selected(item: ItemData)

@export var slot_scene: PackedScene

@onready var window: Control = $Window
@onready var grid: GridContainer = %Grid
@onready var hotbar: HBoxContainer = $Hotbar

var inventory: Inventory
var hotbar_slots: Array[SlotUI] = []
var selected_slot: int = 0


func _ready() -> void:
	window.hide()


func set_inventory(new_inventory: Inventory) -> void:
	if inventory:
		inventory.changed.disconnect(_refresh)

	inventory = new_inventory

	# Create the inventory slots
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()

	for i in inventory.slots.size():
		var slot := slot_scene.instantiate() as SlotUI
		grid.add_child(slot)

	# Create the four hotbar slots
	for child in hotbar.get_children():
		hotbar.remove_child(child)
		child.queue_free()

	hotbar_slots.clear()

	for i in range(mini(4, inventory.slots.size())):
		var slot := slot_scene.instantiate() as SlotUI
		hotbar.add_child(slot)
		hotbar_slots.append(slot)

	inventory.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	# Update the inventory display
	for i in inventory.slots.size():
		(grid.get_child(i) as SlotUI).show_stack(inventory.slots[i])

	# Update the hotbar display
	for i in hotbar_slots.size():
		hotbar_slots[i].show_stack(inventory.slots[i])

	_refresh_selection()


func _refresh_selection() -> void:
	for i in hotbar_slots.size():
		hotbar_slots[i].set_selected(i == selected_slot)

	if selected_slot < inventory.slots.size():
		var stack = inventory.slots[selected_slot]
		hotbar_item_selected.emit(stack.item if stack else null)


func _select_slot(index: int) -> void:
	if index < 0 or index >= hotbar_slots.size():
		return

	selected_slot = index
	_refresh_selection()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("INVENTORY"):
		window.visible = not window.visible

	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_1:
				_select_slot(0)
			KEY_2:
				_select_slot(1)
			KEY_3:
				_select_slot(2)
			KEY_4:
				_select_slot(3)
