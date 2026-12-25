class_name FishingRodData
extends EquipableData

@export var cast_range: float = 80.0

func use(_user: Node2D) -> void:
	print("Cast ", display_name)
