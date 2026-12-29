extends CanvasLayer

@onready var hunger_bar: Range = $HungerBar
@onready var player: CharacterBody2D = get_parent()

func _ready() -> void:
	player.hunger_changed.connect(_on_hunger_changed)

func _on_hunger_changed(current: float, max_value: float) -> void:
	hunger_bar.max_value = max_value
	hunger_bar.value = current
