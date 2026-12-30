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
	# Check that both slot indexes are valid.
	if a < 0 or b < 0 or a >= slots.size() or b >= slots.size():
		return

	# Nothing to do if both indexes are the same.
	if a == b:
		return

	var source: ItemStack = slots[a]
	var destination: ItemStack = slots[b]

	# Nothing to move if the source is empty.
	if source == null:
		return

	# Move directly if the destination is empty.
	if destination == null:
		slots[b] = source
		slots[a] = null
		emit_changed()
		return

	# Merge if both slots contain the same item.
	if source.item == destination.item:
		var space := destination.item.max_stack - destination.quantity
		var amount_to_move := mini(space, source.quantity)

		if amount_to_move <= 0:
			return

		destination.quantity += amount_to_move
		source.quantity -= amount_to_move

		if source.quantity <= 0:
			slots[a] = null

		emit_changed()
		return

	# Swap if the items are different.
	slots[a] = destination
	slots[b] = source
	emit_changed()

## Empties a slot and returns what was in it.
func take_slot(index: int) -> ItemStack:
	if index < 0 or index >= slots.size() or slots[index] == null:
		return null
	var stack := slots[index]
	slots[index] = null
	emit_changed()
	return stack
	
func copy() -> Inventory:
	var result := Inventory.new()
	for stack in slots:
		result.slots.append(ItemStack.create(stack.item, stack.quantity) if stack else null)
	return result
