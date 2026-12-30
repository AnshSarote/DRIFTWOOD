
class_name InventoryUI
extends CanvasLayer

const HAND_CURSOR = preload("res://Inventory/inventory_ui_pack/ui_3x/cursors/cursor_hand.png")
const GRAB_CURSOR = preload("res://Inventory/inventory_ui_pack/ui_3x/cursors/cursor_grab.png")

signal hotbar_item_selected(item: ItemData)
signal pickup_pressed
signal item_dropped(item: ItemData, amount: int)
@onready var pickup_button: Button = $PickUpButton
var _pointer := Vector2.ZERO

@export var slot_scene: PackedScene

@onready var window: Control = $Window
@onready var grid: GridContainer = %Grid
@onready var hotbar: HBoxContainer = $Hotbar

var inventory: Inventory
var hotbar_slots: Array[SlotUI] = []
var selected_slot: int = 0

var small_hand_cursor: ImageTexture
var small_grab_cursor: ImageTexture


func _ready() -> void:
	window.hide()
	
	pickup_button.hide()
	pickup_button.pressed.connect(pickup_pressed.emit)

	small_hand_cursor = resize_cursor(HAND_CURSOR)
	small_grab_cursor = resize_cursor(GRAB_CURSOR)


func _process(_delta: float) -> void:
	if not window.visible:
		return

	if get_viewport().gui_is_dragging():
		Input.set_custom_mouse_cursor(
			small_grab_cursor,
			Input.CURSOR_ARROW,
			Vector2(9, 2)
		)
	else:
		Input.set_custom_mouse_cursor(
			small_hand_cursor,
			Input.CURSOR_ARROW,
			Vector2(9, 2)
		)


func resize_cursor(texture: Texture2D) -> ImageTexture:
	var image := texture.get_image()
	image.resize(30, 30, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(image)


func set_inventory_cursor(active: bool) -> void:
	if active:
		Input.set_custom_mouse_cursor(
			small_hand_cursor,
			Input.CURSOR_ARROW,
			Vector2(9, 2)
		)
	else:
		Input.set_custom_mouse_cursor(null)


func set_inventory(new_inventory: Inventory) -> void:
	if inventory:
		inventory.changed.disconnect(_refresh)

	inventory = new_inventory
	inventory.slots.resize(20)

	# Create upper inventory slots.
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()

	for i in range(4, inventory.slots.size()):
		var slot := slot_scene.instantiate() as SlotUI
		slot.set_slot_index(i, false)
		slot.drop_requested.connect(_on_slot_drop_requested)
		slot.dragged_out.connect(_on_slot_dragged_out)
		grid.add_child(slot)

	# Create four hotbar slots.
	for child in hotbar.get_children():
		hotbar.remove_child(child)
		child.queue_free()

	hotbar_slots.clear()

	for i in range(mini(4, inventory.slots.size())):
		var slot := slot_scene.instantiate() as SlotUI
		slot.set_slot_index(i, true)
		slot.drop_requested.connect(_on_slot_drop_requested)
		slot.dragged_out.connect(_on_slot_dragged_out)
		hotbar.add_child(slot)
		hotbar_slots.append(slot)

	inventory.changed.connect(_refresh)
	_refresh()

	print("Inventory capacity: ", inventory.slots.size())
	print("Upper inventory slots created: ", grid.get_child_count())


func _refresh() -> void:
	for i in grid.get_child_count():
		var inventory_index := i + 4
		(grid.get_child(i) as SlotUI).show_stack(inventory.slots[inventory_index])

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
		set_inventory_cursor(window.visible)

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


func _on_slot_drop_requested(
	from_index: int,
	from_is_hotbar: bool,
	to_index: int,
	to_is_hotbar: bool
) -> void:
	inventory.move_slot(from_index, to_index)

# Remember where the mouse or finger was, to know where a drag ended.
func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_pointer = event.position


func set_pickup_available(available: bool) -> void:
	pickup_button.visible = available


func _on_slot_dragged_out(index: int) -> void:
	# Letting go on the panel's border or a gap just cancels the drag.
	if window.visible and window.get_global_rect().has_point(_pointer):
		return
	if hotbar.get_global_rect().has_point(_pointer):
		return

	var stack := inventory.take_slot(index)
	if stack:
		item_dropped.emit(stack.item, stack.quantity)
