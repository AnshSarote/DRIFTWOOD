extends CanvasLayer

@onready var hunger_bar: Range = $HungerBar
@onready var health_bar: Range = $HealthBar
@onready var player: CharacterBody2D = get_parent()

func _ready() -> void:
	player.hunger_changed.connect(_on_hunger_changed)
	player.health_changed.connect(_on_health_changed)

func _on_hunger_changed(current: float, max_value: float) -> void:
	hunger_bar.max_value = max_value
	hunger_bar.value = current

func _on_health_changed(current: float, max_value: float) -> void:
	health_bar.max_value = max_value
	health_bar.value = current
