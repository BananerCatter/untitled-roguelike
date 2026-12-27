extends Node2D

signal room_revealed
signal room_entered(room: Node2D)

const DOOR_DETECTION_SCENE = preload("res://scenes/door_detection.tscn")
const DOOR_INTERACTABLE_SCENE = preload("res://scenes/DoorInteractable.tscn")
@export var room_width: int = 13
@export var room_height: int = 9

const TILE_SIZE: int = 32
var darkness_overlay: Polygon2D
var door_blockers: Dictionary = {}
var locked_doors: Dictionary = {}
var connected_doors: Dictionary = {}
var encounter_active: bool = false
var encounter_completed: bool = false
var living_enemies: int = 0
var enemies_spawned: bool = false
var spawned_enemies: Array[Node2D] = []

func _ready() -> void:
	for door in get_exits():
		var detection = DOOR_DETECTION_SCENE.instantiate()
		add_child(detection)
		
		detection.position = door.position - (door.position - Vector2(room_width * TILE_SIZE / 2.0, room_height * TILE_SIZE / 2.0)).normalized() * 32.0
		detection.player_entered.connect(_on_door_player_entered)
		
	darkness_overlay = Polygon2D.new()
	darkness_overlay.name = "DarknessOverlay"
	darkness_overlay.position = Vector2(16,16)
	darkness_overlay.polygon= PackedVector2Array([
		Vector2(0,0),
		Vector2(room_width * TILE_SIZE, 0),
		Vector2(room_width * TILE_SIZE, room_height * TILE_SIZE),
		Vector2(0, room_height * TILE_SIZE)
	]) 
	darkness_overlay.color = Color(0,0,0,0.85)
	darkness_overlay.z_index = 10
	add_child(darkness_overlay)

func _on_door_player_entered() -> void:
	if encounter_completed:
		return
	room_revealed.emit()
	room_entered.emit(self)
	print("Room revealed: ", name)

func get_exits() -> Array[Marker2D]:
	var doors: Array[Marker2D] = []
	
	for child in get_children():
		if child is Marker2D:
			doors.append(child)
			
	return doors
		

func get_door(direction: String) -> Marker2D:
	for door in get_exits():
		if door.name == direction:
			return door
	return null

func reveal() -> void:
	if darkness_overlay == null:
		return
	
	var tween = create_tween()
	tween.tween_property(darkness_overlay, "color:a", 0.0, 1.0)
	tween.tween_callback(darkness_overlay.queue_free)

func close_doors() -> void:
	for door in get_exits():
		var blocker := StaticBody2D.new()
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		var visual := ColorRect.new()

		visual.color = Color(1, 0, 0, 0.5)
		visual.size = Vector2(32, 32)
		visual.position = Vector2(-16, -16)
		visual.mouse_filter = Control.MOUSE_FILTER_IGNORE

		blocker.add_child(visual)

		shape.size = Vector2(32, 32)
		collision.shape = shape
		blocker.add_child(collision)

		blocker.position = door.position
		add_child(blocker)
		
		
		if locked_doors.has(door.name):
			var door_interactable: DoorInteractable = DOOR_INTERACTABLE_SCENE.instantiate()
			door_interactable.room = self
			door_interactable.direction = door.name
			door_interactable.name = "DoorInteractable"

			blocker.add_child(door_interactable)

		door_blockers[door.name] = blocker

func start_encounter(enemy_scene: PackedScene, enemy_count: int) -> void:
	if encounter_active or encounter_completed:
		return

	encounter_active = true
	close_doors.call_deferred()
	_spawn_enemies.call_deferred(enemy_scene, enemy_count)

func open_doors() -> void:
	if not encounter_active:
		return

	var enemies: Array[Node] = []

	for child in get_children():
		if child.is_in_group("enemy"):
			enemies.append(child)

	for enemy in enemies:
		enemy.force_death()

	for direction in door_blockers.keys():
		if locked_doors.has(direction):
			continue

		door_blockers[direction].queue_free()
		door_blockers.erase(direction)

	encounter_active = false
	encounter_completed = true

func open_door(direction: String) -> void:
	if not door_blockers.has(direction):
		return

	var blocker: StaticBody2D = door_blockers[direction]
	blocker.queue_free()
	door_blockers.erase(direction)

func lock_door(direction: String) -> void:
	locked_doors[direction] = true

func unlock_door(direction: String) -> void:
	unlock_door_local(direction)

	if connected_doors.has(direction):
		var connection: Dictionary = connected_doors[direction]
		var other_room = connection["room"]
		var other_direction: String = connection["direction"]

		other_room.unlock_door_local(other_direction)


func unlock_door_local(direction: String) -> void:
	locked_doors.erase(direction)
	open_door(direction)


func _spawn_enemies(enemy_scene: PackedScene, enemy_count: int) -> void:
	if enemies_spawned:
		return

	enemies_spawned = true

	if enemy_scene == null:
		push_warning("Enemy scene has not been assigned!")
		return

	var walkable_tiles: Array[Vector2i] = []

	for y in range(6):
		for x in range(6):
			walkable_tiles.append(Vector2i(x, y))

	for y in range(3):
		for x in range(7, 10):
			walkable_tiles.append(Vector2i(x, y))

	var tilemap: TileMapLayer = get_node("tilemap")
	var used_rect := tilemap.get_used_rect()

	var min_x := used_rect.position.x + int(used_rect.size.x * 0.35)
	var max_x := used_rect.position.x + int(used_rect.size.x * 0.65)
	var min_y := used_rect.position.y + int(used_rect.size.y * 0.35)
	var max_y := used_rect.position.y + int(used_rect.size.y * 0.65)

	var valid_cells: Array[Vector2i] = []

	for cell in tilemap.get_used_cells():
		if tilemap.get_cell_atlas_coords(cell) not in walkable_tiles:
			continue

		if cell.x < min_x or cell.x > max_x:
			continue

		if cell.y < min_y or cell.y > max_y:
			continue

		valid_cells.append(cell)

	valid_cells.shuffle()

	var player: Node2D = get_tree().get_first_node_in_group("player")
	var spawned_positions: Array[Vector2] = []

	for cell in valid_cells:
		if living_enemies >= enemy_count:
			break

		var candidate_position := tilemap.to_global(
			tilemap.map_to_local(cell)
		)

		if player != null and candidate_position.distance_to(player.global_position) < TILE_SIZE * 3:
			continue

		var occupied := false

		for child in get_children():
			if not child is Node2D:
				continue

			if child is KeyPickup or child is NPC:
				if child.global_position.distance_to(candidate_position) < TILE_SIZE * 2:
					occupied = true
					break

			if child.find_child("Interactable", true, false) != null:
				if child.global_position.distance_to(candidate_position) < TILE_SIZE * 2:
					occupied = true
					break

		for position in spawned_positions:
			if position.distance_to(candidate_position) < TILE_SIZE * 2:
				occupied = true
				break

		if occupied:
			continue

		var enemy = enemy_scene.instantiate()
		spawned_enemies.append(enemy)
		enemy.connect("enemy_died", _on_enemy_died)

		add_child.call_deferred(enemy)
		enemy.set_deferred("global_position", candidate_position)

		spawned_positions.append(candidate_position)
		living_enemies += 1

	print("Enemies spawned in ", name, ": ", living_enemies)


func _on_enemy_died(_enemy_id: StringName) -> void:
	living_enemies = maxi(living_enemies - 1, 0)

	print("Enemies remaining in ", name, ": ", living_enemies)

	if living_enemies == 0:
		open_doors()

func kill_all_enemies() -> void:
	if not encounter_active:
		return

	for enemy in spawned_enemies.duplicate():
		if is_instance_valid(enemy):
			enemy.force_death()
