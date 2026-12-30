class_name FoodData
extends EquipableData

@export var hunger_restore: float = 25.0

func use(player) -> void:
	if player.hunger >= player.max_hunger:
		return
	if player.inventory.remove_item(self, 1):
		player.restore_hunger(hunger_restore)
