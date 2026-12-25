class_name SlotUI
extends PanelContainer

@onready var icon: TextureRect = $Icon
@onready var quantity: Label = $Quantity

func show_stack(stack: ItemStack) -> void:
	icon.texture = stack.item.icon if stack else null
	quantity.text = str(stack.quantity) if stack and stack.quantity > 1 else ""
