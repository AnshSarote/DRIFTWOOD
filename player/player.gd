
extends CharacterBody2D

# Movement settings
@export var speed: float = 150.0

# Ocean boundary settings
var boundary_blocked := false
var boundary_direction := Vector2.ZERO

# Hunger system
signal hunger_changed(current: float, max_value: float)
@export var max_hunger: float = 100.0
@export var hunger_drain_per_second: float = 0.5
@export var chop_hunger_cost: float = 3.0
var hunger: float = 100.0

# Health system
signal health_changed(current: float, max_value: float)
signal died
@export var max_health: float = 100.0
@export var starve_damage_per_second: float = 2.0
var health: float = 100.0
var is_dead: bool = false

# Respawn settings
@export var respawn_delay: float = 1.5
var spawn_position: Vector2

@export var chop_offset: float = 16.0

# Player cutting trees
@onready var chop_area: Area2D = $ChopArea

# Player sprite and facing direction
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var facing: Vector2 = Vector2.DOWN

# Inventory variables
@export var inventory: Inventory
@onready var inventory_ui: InventoryUI = $InventoryUI
var equipped: EquipableData
var is_chopping: bool = false

const PICKUP_SCENE := preload("res://Inventory/Pickups/item_pickup.tscn")
var nearby_pickups: Array[ItemPickup] = []


# Initializes the player, inventory, hunger and health.
func _ready() -> void:
	spawn_position = global_position
	inventory = inventory.duplicate_deep()

	inventory_ui.hotbar_item_selected.connect(_on_hotbar_item_selected)
	inventory_ui.set_inventory(inventory)
	inventory_ui.pickup_pressed.connect(pick_up)
	inventory_ui.item_dropped.connect(drop_item)
	inventory.slots.resize(20)

	sprite.animation_finished.connect(_on_animation_finished)
	update_chop_area()

	hunger = max_hunger
	hunger_changed.emit(hunger, max_hunger)

	health = max_health
	health_changed.emit(health, max_health)


# Handles movement, hunger, chopping, and player animations.
func _physics_process(delta: float) -> void:
	if is_dead:
		return

	drain_hunger(hunger_drain_per_second * delta)

	if hunger <= 0.0:
		take_damage(starve_damage_per_second * delta)
		if is_dead:
			return

	if is_chopping:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if Input.is_action_just_pressed("CHOP"):
		start_chop()
		return

	if Input.is_action_just_pressed("USE"):
		use_equipped()

	# Get movement input.
	var direction := Input.get_vector("LEFT", "RIGHT", "UP", "DOWN")

	# Prevent movement further into the ocean boundary.
	if boundary_blocked and direction.dot(boundary_direction) > 0:
		direction = Vector2.ZERO

	velocity = direction * speed

	# Remember the player's last facing direction.
	if direction != Vector2.ZERO:
		facing = direction
		update_chop_area()

	# Play horizontal movement animations.
	if abs(facing.x) > abs(facing.y):
		sprite.flip_h = facing.x < 0
		sprite.play("walk_right" if direction != Vector2.ZERO else "idle_right")

	# Play upward movement animations.
	elif facing.y < 0:
		sprite.flip_h = false
		sprite.play("walk_back" if direction != Vector2.ZERO else "idle_back")

	# Play downward movement animations.
	else:
		sprite.flip_h = false
		sprite.play("walk_front" if direction != Vector2.ZERO else "idle_front")

	move_and_slide()


# Stops the player and remembers the direction they entered the boundary from.
func block_at_boundary() -> void:
	boundary_direction = velocity.normalized()

	if boundary_direction == Vector2.ZERO:
		boundary_direction = facing.normalized()

	boundary_blocked = true
	velocity = Vector2.ZERO


# Turns the player toward the island after the screen fades to black.
func turn_around() -> void:
	facing = -boundary_direction
	update_chop_area()

	if abs(facing.x) > abs(facing.y):
		sprite.flip_h = facing.x < 0
		sprite.play("idle_right")
	elif facing.y < 0:
		sprite.flip_h = false
		sprite.play("idle_back")
	else:
		sprite.flip_h = false
		sprite.play("idle_front")


# Moves the chopping area to the side the player is facing.
func update_chop_area() -> void:
	if abs(facing.x) > abs(facing.y):
		chop_area.position = Vector2(chop_offset * sign(facing.x), 0)
	elif facing.y < 0:
		chop_area.position = Vector2(0, -chop_offset)
	else:
		chop_area.position = Vector2(0, chop_offset)


# Uses the currently equipped item if it is available in the inventory.
func use_equipped() -> void:
	if equipped == null:
		return

	if inventory.count_of(equipped) <= 0:
		equipped = null
		return

	equipped.use(self)

	if equipped and inventory.count_of(equipped) <= 0:
		equipped = null


# Updates the equipped item when the player selects a hotbar slot.
func _on_hotbar_item_selected(item: ItemData) -> void:
	equipped = item as EquipableData


# Starts the chopping animation and attempts to hit a nearby tree.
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

	hit_nearby_tree()


# Checks for a nearby tree and deals one hit to it.
func hit_nearby_tree() -> void:
	for body in chop_area.get_overlapping_bodies():
		if body.has_method("hit"):
			body.hit(1)
			break


# Ends chopping when the chopping animation finishes.
func _on_animation_finished() -> void:
	if sprite.animation.begins_with("Cutting_"):
		is_chopping = false


# Reduces hunger and notifies the hunger UI about the new value.
func drain_hunger(amount: float) -> void:
	var new_hunger := clampf(hunger - amount, 0.0, max_hunger)

	if new_hunger != hunger:
		hunger = new_hunger
		hunger_changed.emit(hunger, max_hunger)


# Restores hunger and updates the hunger UI.
func restore_hunger(amount: float) -> void:
	var new_hunger := clampf(hunger + amount, 0.0, max_hunger)

	if new_hunger != hunger:
		hunger = new_hunger
		hunger_changed.emit(hunger, max_hunger)


# Detects the pickup input when the player presses the pickup action.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("PICKUP"):
		pick_up()


# Adds a nearby pickup to the list and enables the pickup button.
func add_nearby_pickup(pickup: ItemPickup) -> void:
	nearby_pickups.append(pickup)
	inventory_ui.set_pickup_available(true)


# Removes a pickup from the list and updates the pickup button.
func remove_nearby_pickup(pickup: ItemPickup) -> void:
	nearby_pickups.erase(pickup)
	inventory_ui.set_pickup_available(not nearby_pickups.is_empty())


# Collects an available nearby item into the player's inventory.
func pick_up() -> void:
	if is_dead:
		return

	for i in range(nearby_pickups.size() - 1, -1, -1):
		var pickup := nearby_pickups[i]
		var before := pickup.amount

		pickup.collect(inventory)

		if pickup.amount < before:
			if pickup.amount == 0:
				remove_nearby_pickup(pickup)
			return


# Creates a pickup in the world when the player drops an inventory item.
func drop_item(item: ItemData, amount: int) -> void:
	var pickup: ItemPickup = PICKUP_SCENE.instantiate()
	pickup.item = item
	pickup.amount = amount

	get_parent().add_child(pickup)
	get_parent().move_child(pickup, get_index())

	pickup.global_position = global_position + Vector2(0, 10)


# Reduces player health and triggers death when health reaches zero.
func take_damage(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return

	health = maxf(health - amount, 0.0)
	health_changed.emit(health, max_health)

	if health == 0.0:
		die()


# Restores player health without exceeding maximum health.
func heal(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return

	health = minf(health + amount, max_health)
	health_changed.emit(health, max_health)


# Stops the player, plays the death state, and respawns after a delay.
func die() -> void:
	is_dead = true
	velocity = Vector2.ZERO
	sprite.stop()
	died.emit()

	await get_tree().create_timer(respawn_delay).timeout
	respawn()


# Resets the player position, hunger, health and boundary state.
func respawn() -> void:
	global_position = spawn_position
	facing = Vector2.DOWN

	boundary_blocked = false
	boundary_direction = Vector2.ZERO

	update_chop_area()
	is_chopping = false

	hunger = max_hunger
	hunger_changed.emit(hunger, max_hunger)

	health = max_health
	health_changed.emit(health, max_health)

	is_dead = false


# Changes the position where the player will respawn.
func set_respawn_point(point: Vector2) -> void:
	spawn_position = point
