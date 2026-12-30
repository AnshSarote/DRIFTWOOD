
class_name SlotUI
extends PanelContainer

signal drop_requested(
	from_index: int,
	from_is_hotbar: bool,
	to_index: int,
	to_is_hotbar: bool
)
signal drag_started
signal drag_ended
signal dragged_out(index: int)

@onready var icon: TextureRect = $Icon
@onready var quantity: Label = $Quantity
@onready var selection: TextureRect = $Selection

var slot_index: int = -1
var is_hotbar_slot: bool = false
var stack: ItemStack
var _is_drag_source: bool = false


func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quantity.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selection.mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_slot_index(index: int, hotbar: bool = false) -> void:
	slot_index = index
	is_hotbar_slot = hotbar


func show_stack(new_stack: ItemStack) -> void:
	stack = new_stack
	icon.texture = stack.item.icon if stack else null
	quantity.text = str(stack.quantity) if stack and stack.quantity > 1 else ""


func set_selected(selected: bool) -> void:
	selection.visible = selected
	
			
func _get_drag_data(_at_position: Vector2) -> Variant:
	if stack == null or slot_index < 0:
		return null

	var preview := TextureRect.new()
	preview.texture = icon.texture
	preview.custom_minimum_size = Vector2(32, 32)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	set_drag_preview(preview)
	preview.z_index = 100  
	_is_drag_source = true
	
	drag_started.emit()

	return {
		"from_index": slot_index,
		"from_hotbar": is_hotbar_slot
	}


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not data is Dictionary:
		return false

	return data.has("from_index") and slot_index >= 0


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	drop_requested.emit(
		int(data["from_index"]),
		bool(data["from_hotbar"]),
		slot_index,
		is_hotbar_slot
	)

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		drag_ended.emit()
		if _is_drag_source:
			_is_drag_source = false
			if not get_viewport().gui_is_drag_successful():
				dragged_out.emit(slot_index)
