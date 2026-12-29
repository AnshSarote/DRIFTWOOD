
extends CharacterBody2D

# Movement settings
@export var speed: float = 150.0

signal hunger_changed(current: float, max_value: float)

# Hunger settings
@export var max_hunger: float = 100.0
@export var hunger_drain_per_second: float = 0.5
@export var chop_hunger_cost: float = 3.0
var hunger: float = 100.0

@export var chop_offset: float = 16.0

# Player cutting trees
@onready var chop_area: Area2D = $ChopArea

# Player sprite and facing direction
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var facing: Vector2 = Vector2.DOWN

# Inventory Variables
@export var inventory: Inventory
@onready var inventory_ui: InventoryUI = $InventoryUI
var equipped: EquipableData
var is_chopping: bool = false

func _ready() -> void:
	inventory = inventory.duplicate_deep()

	inventory_ui.hotbar_item_selected.connect(_on_hotbar_item_selected)

	inventory_ui.set_inventory(inventory)
	inventory.slots.resize(20)
	sprite.animation_finished.connect(_on_animation_finished)
	update_chop_area()
	
	hunger = max_hunger
	hunger_changed.emit(hunger, max_hunger)
	
func _physics_process(delta: float) -> void:
	
	drain_hunger(hunger_drain_per_second * delta)

	# Returning early stops movement code from overriding the "cutting" animation
	
	# Returning early stops movement code from overriding the "cutting" animation
	if is_chopping:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if Input.is_action_just_pressed("CHOP"):
		start_chop()
		return
		
	
	# Get movement input
	var direction = Input.get_vector("LEFT", "RIGHT", "UP", "DOWN")

	velocity = direction * speed

	# Remember the last facing direction
	if direction != Vector2.ZERO:
		facing = direction
		update_chop_area()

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

func update_chop_area() -> void:
	if abs(facing.x) > abs(facing.y):
		chop_area.position = Vector2(chop_offset * sign(facing.x), 0)
	elif facing.y < 0:
		chop_area.position = Vector2(0, -chop_offset)
	else:
		chop_area.position = Vector2(0, chop_offset)

# equip item from inventory
func use_equipped() -> void:
	if equipped:
		equipped.use(self)

func _on_hotbar_item_selected(item: ItemData) -> void:
	equipped = item as EquipableData

func start_chop() -> void:
	is_chopping = true
	drain_hunger(chop_hunger_cost)

	if abs(facing.x) > abs(facing.y):
		sprite.flip_h = facing.x < 0
		sprite.play("Cutting_front")
	elif facing.y < 0:
		sprite.flip_h = false
		sprite.play("Cutting_up")
	else:
		sprite.flip_h = false
		sprite.play("Cutting_down")

	# Optional: uncomment to delay the tree shake until mid-swing
	# await get_tree().create_timer(0.15).timeout
	hit_nearby_tree()

func hit_nearby_tree() -> void:
	for body in chop_area.get_overlapping_bodies():
		if body.has_method("hit"):
			body.hit(1)
			break # Hit only one tree per swing

func _on_animation_finished() -> void:
	
	if sprite.animation.begins_with("Cutting_"):
		is_chopping = false
		


func drain_hunger(amount: float) -> void:
	var new_hunger := clampf(hunger - amount, 0.0, max_hunger)
	if new_hunger != hunger:
		hunger = new_hunger
		hunger_changed.emit(hunger, max_hunger)

func restore_hunger(amount: float) -> void:
	var new_hunger := clampf(hunger + amount, 0.0, max_hunger)
	if new_hunger != hunger:
		hunger = new_hunger
		hunger_changed.emit(hunger, max_hunger)
