
extends CharacterBody2D

# Movement settings
@export var speed: float = 150.0

# Player sprite and facing direction
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var facing: Vector2 = Vector2.DOWN

# Inventory Variables
@export var inventory: Inventory
@onready var inventory_ui: InventoryUI = $InventoryUI
var equipped: EquipableData

func _ready() -> void:
	inventory = inventory.duplicate_deep()

	inventory_ui.hotbar_item_selected.connect(_on_hotbar_item_selected)

	inventory_ui.set_inventory(inventory)
	
func _physics_process(_delta: float) -> void:
	# Get movement input
	var direction = Input.get_vector("LEFT", "RIGHT", "UP", "DOWN")

	velocity = direction * speed

	# Remember the last facing direction
	if direction != Vector2.ZERO:
		facing = direction

	# Handle horizontal animations
	if abs(facing.x) > abs(facing.y):
		sprite.flip_h = facing.x < 0
		sprite.play("walk_right" if direction != Vector2.ZERO else "idle_right")

	# Handle upward animations
	elif facing.y < 0:
		sprite.flip_h = false
		sprite.play("walk_back" if direction != Vector2.ZERO else "idle_back")

	# Handle downward animations
	else:
		sprite.flip_h = false
		sprite.play("walk_front" if direction != Vector2.ZERO else "idle_front")

	# Apply movement and collision
	move_and_slide()

# equip item from inventory
func use_equipped() -> void:
	if equipped:
		equipped.use(self)

func _on_hotbar_item_selected(item: ItemData) -> void:
	equipped = item as EquipableData
