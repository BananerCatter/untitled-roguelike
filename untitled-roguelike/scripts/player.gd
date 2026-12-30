class_name Player extends CharacterBody2D

signal hp_changed(hp_value: float)
signal stamina_changed(stamina_value:float)
signal update_inventory
signal open_chest
signal currency_changed(amount: int)
signal small_keys_changed(amount: int)
signal update_stats(stats:Stats)
signal reveal_full_dungeon_map_requested(duration: float)

var currency: int = 0
var small_keys: int = 0

@export var stats: Stats
@export var inventory:Inventory
var facing_direction : Vector2 = Vector2.DOWN

@export var max_speed: float
@export var speed: float
@export var dash_mult: float 
var hp: int 
var max_hp: int
var hitbox: Hitbox

@export var acceleration: float
@export var timer: Timer 
@export var dash_cooldown: Timer
@export var status_handler: StatusHandler
var can_dash:bool = true
var unlimited_stamina_timer: Timer

@export var hitbox_shape: Shape2D

var held_item: HeldItem
@export var stamina_timer: Timer 
@export var debug_status: PackedScene
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var invulnerability_timer: Timer = $InvulnerabilityTimer
var can_heavy:bool

var selected_preview_item: Item
var preview_throw_speed: float = 100.0
var preview_flight_duration: float = 0.9
var preview_throw_height: float = 36.0

var current_movement_state: String
var current_attacking_state: String

func _ready() -> void:
	can_heavy = true
	print(inventory)
	max_hp=stats.current_max_health
	@warning_ignore("integer_division")
	stats.call_deferred("take_damage", 0)
	hp_changed.emit(100)
	@warning_ignore("integer_division")
	stamina_changed.emit((stats.stamina*100/stats.current_stamina))
	stats.start_stamina_timer.connect(_start_stamina_timer)
	stats.reveal_full_dungeon_map_requested.connect(_on_reveal_full_dungeon_map_requested)
	
	unlimited_stamina_timer = Timer.new()
	unlimited_stamina_timer.one_shot = true
	add_child(unlimited_stamina_timer)
	unlimited_stamina_timer.timeout.connect(_on_unlimited_stamina_timeout)
	stats.unlimited_stamina_requested.connect(_start_unlimited_stamina)
	
	inventory.get_slots()
	stamina_timer.set_wait_time(stats.stamina_cooldown)
	stamina_timer.one_shot = true
	print(stamina_timer.wait_time)
	await (get_tree().physics_frame)
	if debug_status:
		stats._add_status_effect.emit(debug_status.instantiate())
	
	
func take_damage(damage:int) -> void:
	stats.take_damage(damage)
	
	
	
func heal(damage:int) -> void:

	stats.take_damage(-damage)

func _input(event: InputEvent) -> void:
#Debug lines to test out the hp ui, remember to remove these lines and change the key actions for "1" and "2" once we have some real enemies !!!
		if event.is_action_pressed("debug_add_hp"):
			heal(10)
		if event.is_action_pressed("debug_deal_damage"):
			take_damage(10)

		if event.is_action_released("interact"):
			open_chest.emit(inventory)
			
func get_input() -> Vector2:
	var direction = Input.get_vector("left", "right", "up", "down")
	if direction!= Vector2.ZERO:
		facing_direction = direction
	return direction

func on_item_picked_up(item: Item):
	inventory.add_item(item)
	
	

func _on_item_selected(item: Item) -> void:
	if not item or not inventory.has_item(item):
		return

	if item.item_type == Item.TYPE.consumable_item:
		if item is ConsumableItem:
			var consumable := item as ConsumableItem

			if consumable.use_scene:
				var bomb := consumable.use_scene.instantiate() as Bomb

				if bomb == null:
					push_error("Consumable scene is not a Bomb!")
					return

				get_tree().current_scene.add_child(bomb)
				bomb.global_position = global_position

				var direction := get_global_mouse_position() - global_position
				var target_distance := minf(direction.length(), preview_throw_speed * preview_flight_duration)

				if direction.is_zero_approx():
					direction = facing_direction

				var weapon_damage := stats.current_damage

				if held_item is HeldWeapon:
					weapon_damage += held_item.damage

				bomb.launch(direction, stats, weapon_damage, target_distance)

				inventory.remove_item(item)
				update_inventory.emit()
				return

		if item.has_method("_on_use"):
			stats.use_consumable(item._on_use())
			inventory.remove_item(item)
			update_inventory.emit()

	if item.item_type == Item.TYPE.weapon_item:
		if held_item and inventory.has_item(item):
			held_item.queue_free()

		if inventory.has_item(item):
			held_item = item.held_weapon.instantiate()
			held_item.item_from = item
			add_child(held_item)

			if held_item.has_signal("give_projectile"):
				held_item.give_projectile.connect(_shoot_projectile)



func get_items_from_chest(item_dict:Dictionary[Item,int], key_item:Item):
	if inventory.has_item(key_item):
		inventory.remove_item(key_item)
	inventory.get_items_from_dict(item_dict)

func lose_stamina(lost_stamina:int):
	stats.lose_stamina(lost_stamina)

func weapon_orbit_mouse(delta:float):
	if held_item.animation_manager.state_machine.get_current_node().to_lower() == "reset" or held_item.animation_manager.state_machine.get_current_node().to_lower() == "pull":
		var direction = get_global_mouse_position() - held_item.global_position
		if direction.length() >8:
			held_item.global_rotation = lerp_angle(held_item.global_rotation, direction.angle(), delta*held_item.rotation_speed)

func _shoot_projectile(projectile:Projectile):
	projectile.direction = held_item.transform.get_scale()
	owner.add_child(projectile)
	projectile.global_transform = held_item.muzzle.global_transform

func _physics_process(delta: float) -> void:
	
	if(stats.health<=0):
		SignalBus.game_over.emit()

	if DialogueManager.dialogue_open:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if stats.stamina_cooldown_over && stats.stamina <= stats.current_stamina:
		stats.recover_stamina(delta)

	if DialogueManager.dialogue_open:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if held_item:
		weapon_orbit_mouse(delta)
	update_stats.emit(stats)
	move_and_slide()

func _on_dash_cooldown_timeout() -> void:
	can_dash = true

func _start_stamina_timer() -> void:
	stats.stamina_cooldown_over = false
	stamina_timer.start()
	await stamina_timer.timeout
	stats.stamina_cooldown_over = true
	
func add_currency(amount: int) -> void:
	if amount <= 0:
		return

	currency += amount
	currency_changed.emit(currency)
	print("Currency: ", currency)

func spend_currency(amount: int) -> bool:
	if amount <= 0 or currency < amount:
		return false

	currency -= amount
	currency_changed.emit(currency)
	return true

func _on_hurtbox_hit_received(_damage: float) -> void:
	hurtbox.disable()
	invulnerability_timer.start()


func _on_invulnerability_timer_timeout() -> void:
	hurtbox.enable()

func add_small_key(amount: int = 1) -> void:
	if amount <= 0:
		return

	small_keys += amount
	small_keys_changed.emit(small_keys)
	print("Small keys: ", small_keys)

func use_small_key() -> bool:
	if small_keys <= 0:
		return false

	small_keys -= 1
	small_keys_changed.emit(small_keys)
	print("Small keys: ", small_keys)
	return true


func _on_movement_state_machine_changed_state(state_name: String) -> void:
	current_movement_state = state_name


func _on_attack_state_machine_changed_state(state_name: String) -> void:
	current_attacking_state = state_name

func _start_unlimited_stamina(duration: float) -> void:
	unlimited_stamina_timer.start(duration)

func _on_unlimited_stamina_timeout() -> void:
	stats.unlimited_stamina = false

func _on_reveal_full_dungeon_map_requested(duration: float) -> void:
	reveal_full_dungeon_map_requested.emit(duration)

func _on_selected_item_changed(item: Item) -> void:
	selected_preview_item = item

	if item is ConsumableItem:
		var consumable := item as ConsumableItem

		if consumable.use_scene:
			var bomb := consumable.use_scene.instantiate() as Bomb

			if bomb:
				preview_throw_speed = bomb.throw_speed
				preview_flight_duration = bomb.flight_duration
				preview_throw_height = bomb.throw_height
				bomb.free()

	queue_redraw()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not selected_preview_item:
		return

	if not inventory.has_item(selected_preview_item):
		return

	if not selected_preview_item is ConsumableItem:
		return

	var consumable := selected_preview_item as ConsumableItem

	if not consumable.use_scene:
		return
	
	var mouse_vector := to_local(get_global_mouse_position())
	var direction := mouse_vector.normalized()

	if direction.is_zero_approx():
		direction = facing_direction
	
	var max_distance := preview_throw_speed * preview_flight_duration
	var travel_distance := minf(mouse_vector.length(), max_distance)

	var bomb_shape := CircleShape2D.new()
	bomb_shape.radius = 4.0

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = bomb_shape
	query.transform = Transform2D(0.0, global_position)
	query.collision_mask = 1
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [get_rid(), hurtbox.get_rid()]

	var space := get_world_2d().direct_space_state
	
	var clearance_distance := 0.0
	var found_clear_position := false
	var clearance_step := 2.0
	
	while clearance_distance <= travel_distance:
		query.transform = Transform2D(
			0.0,
			global_position + direction * clearance_distance
		)

		var overlaps := space.intersect_shape(query, 8)

		if overlaps.is_empty():
			found_clear_position = true
			break

		clearance_distance += clearance_step
	
	if found_clear_position:
		var remaining_distance := travel_distance - clearance_distance
		query.motion = direction * remaining_distance
		var collisions := space.cast_motion(query)
		if not collisions.is_empty():
			remaining_distance *= collisions[0]

		travel_distance = clearance_distance + remaining_distance

	else:
		travel_distance = 0.0
	
	var points := PackedVector2Array()
	var segments := 24
	
	for i in range(segments + 1):
		var progress := float(i) / float(segments)
		var horizontal_position := direction * travel_distance * progress
		var height := sin(progress * PI) * preview_throw_height

		points.append(horizontal_position + Vector2.UP * height)

	draw_polyline(points, Color(1.0, 0.75, 0.25, 0.85), 2.0, true)
	draw_circle(points[segments], 4.0, Color(1.0, 0.45, 0.1, 0.9))
