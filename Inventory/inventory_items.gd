extends Resource

class_name inv_items

enum ItemType {
	General,
	AXE,
	PICKAXE
}

@export var name : String = " "
@export var icon : Texture2D
@export var type : ItemType = ItemType.General
@export var max_stack: int = 1
