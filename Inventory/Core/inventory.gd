class_name Inventory
extends Resource

@export var slots: Array[ItemStack] = []

# find if the item already exists
func find_slot(item: ItemData) -> int:
	for i in slots.size():
		if slots[i] and slots[i].item == item:
			return i
	return -1

func add_item(item: ItemData, amount: int = 1) -> int:
	if item == null or amount <= 0:
		return amount
	
	var i := find_slot(item)
	if i == -1:
		i = slots.find(null)
		if i == -1:
			return amount # inventory is full
		slots[i] = ItemStack.create(item, 0)
	
	var added := clampi(item.max_stack - slots[i].quantity,0,amount)
	slots[i].quantity += added
	if added > 0:
		emit_changed()
	return amount - added

func count_of(item: ItemData) -> int:
	var i := find_slot(item)
	return slots[i].quantity if i != -1 else 0
	
func remove_item(item: ItemData, amount: int = 1) -> bool:
	if amount <= 0 or count_of(item) < amount:
		return false
	var i := find_slot(item)
	slots[i].quantity -= amount
	if slots[i].quantity == 0:
		slots[i] = null
	emit_changed()
	return true

func move_slot(a: int, b: int) -> void:
	var moved := slots[a]
	slots[a] = slots[b]
	slots[b] = moved
	emit_changed()
	
func copy() -> Inventory:
	var result := Inventory.new()
	for stack in slots:
		result.slots.append(ItemStack.create(stack.item, stack.quantity) if stack else null)
	return result
