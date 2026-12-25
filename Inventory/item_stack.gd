class_name ItemStack
extends Resource

@export var item: ItemData
@export var quantity: int = 1

static func create(new_item: ItemData, amount: int) -> ItemStack:
	var stack := ItemStack.new()
	stack.item = new_item
	stack.quantity = amount
	return stack
	
