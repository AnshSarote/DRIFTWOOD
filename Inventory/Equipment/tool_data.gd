class_name ToolData
extends EquipableData

enum ToolType {AXE, PICKAXE}

@export var tool_type: ToolType = ToolType.AXE
@export var power: int = 1 # damage on non-enemies like trees

func use(_user: Node2D):
	print("Swing", display_name)
