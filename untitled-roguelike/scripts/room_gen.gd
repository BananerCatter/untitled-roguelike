extends Node2D

signal move_player

@export var starting_room: PackedScene
@export var basic_room: PackedScene

@export var key_pickup_scene: PackedScene
@export var chest_scene: PackedScene
@export var npc_scene: PackedScene

@export_group("Enemy Generation")
@export var enemy_scene: PackedScene = preload("res://scenes/base_enemy.tscn")
@export_range(1, 5) var min_enemies: int = 2
@export_range(1, 5) var max_enemies: int = 4

@export_group("NPC Generation")
@export_range(0, 5) var min_npcs: int = 1
@export_range(0, 5) var max_npcs: int = 2

@export_group("Chest Generation")
@export_range(0, 10) var max_chests: int = 3
@export_range(0.0, 1.0, 0.05) var chest_spawn_chance: float = 0.6
@export_range(1, 10) var min_chest_room_distance: int = 3

@export_group("Generation Rules")
@export var grid_width: int = 9
@export var grid_height: int = 9

@export var start_cell: Vector2i = Vector2i(2,8)
@export var end_cell: Vector2i = Vector2i(6,1)

@onready var generated_hallways: TileMapLayer = $GeneratedHallways
@export var buyer_merchant_stock: MerchantStock

var player: CharacterBody2D

const empty: int = 0
const pathI: int = 1
const start: int = 2
const end: int = 3
const branchI:int = 4
const TILE_SIZE: int = 32
const MAX_ROOM_DISPLACEMENT : int = 8
const MIN_DIAGONAL_OFFSET : int = 3

const HALLWAY_SOURCE_ID: int = 0
const HALLWAY_FLOOR: Vector2i = Vector2i(3,1)
const EXTRA_HALLWAY_LENGTH : int = 3

const HALLWAY_WALLS : Array[Vector2i] = [
	Vector2i(8,3),
	Vector2i(8,4),
	Vector2i(8,5),
	Vector2i(8,6)
]

const CORNER_DOWN_RIGHT: Vector2i = Vector2i(6,5)
const CORNER_DOWN_LEFT: Vector2i = Vector2i(7,5)
const CORNER_UP_RIGHT: Vector2i = Vector2i(6,6)
const CORNER_UP_LEFT: Vector2i = Vector2i(7,6)

const CORNER_TURN_DOWN_RIGHT : Array[Vector2i] = [
	Vector2i(0,9),
	Vector2i(2,9),
	Vector2i(4,9)
]
const CORNER_TURN_DOWN_LEFT : Array[Vector2i] = [
	Vector2i(1,9),
	Vector2i(3,9),
	Vector2i(5,9)
]
const CORNER_TURN_UP_RIGHT : Array[Vector2i] = [
	Vector2i(0,10),
	Vector2i(2,10),
	Vector2i(4,10)
]
const CORNER_TURN_UP_LEFT : Array[Vector2i] = [
	Vector2i(1,10),
	Vector2i(3,10),
	Vector2i(5,10)
]

var grid : Array = []

var minimap: Control

var encounter_button: Button
var active_encounter_room: Node2D

func _ready() -> void:
	room_connections.clear()
	grid_create()
	
	if not coords_check(start_cell):
		push_error("Start cell outside the grid broski")
		return 
		
	if not coords_check(end_cell):
		push_error("End cell outside the grid broski")
		return
	
	if start_cell==end_cell :
		push_error("Start and end cell are in the same place bro bro brooo")
		return 
	
	set_start_and_end()
	
	var generated_path = generate_path()
	for cell in generated_path:
		if cell!=start_cell and cell!=end_cell:
			grid[cell.y][cell.x]= pathI
	
	for i in range (generated_path.size()-1):
		connect_rooms(generated_path[i], generated_path[i+1])

	generate_branches(generated_path)
	grid_print()
	generate_rooms()
	link_connected_doors()
	generate_locked_doors()
	var accessible_rooms := get_starting_accessible_rooms()
	print("Starting accessible rooms: ", accessible_rooms.size())
	print("Accessible room cells: ", accessible_rooms)
	debug_room_collision_data(spawned_rooms[start_cell])
	print("Start cell: ", start_cell)
	print("start room exists: ", spawned_rooms.has(start_cell))
	print("Start room : ", spawned_rooms.get(start_cell))
	position_rooms()
	retry_failed_room_placements()
	fix_failed_connections()
	
	var failed_connections = test_one_hallway()
	print("\nTotal failed connections: ", failed_connections.size())
	print("Failed connection data: ", failed_connections)
	if failed_connections.is_empty():
		generate_hallway_floors()
		spawn_chests()
		debug_progression_regions()
		spawn_keys()
		validate_progression()
		spawn_npcs()
		spawn_player()
		create_minimap()

func grid_create() -> void:
	grid.clear()
	
	for y in range (grid_height):
		var row: Array=[]
		
		for x in range (grid_width):
			row.append(0)
			
		grid.append(row)
		
	print("Grid height : ", grid.size())
	print("Row width : ", grid[0].size())

func set_start_and_end() -> void:
	grid[start_cell.y][start_cell.x]= start
	grid[end_cell.y][end_cell.x]= end

func grid_print() -> void:
	for y in range (grid_height):
		var line: String =""
		for x in range (grid_width):
			match grid[y][x]:
				empty :
					line += "."
				start :
					line += "S"
				end :
					line += "E"
				pathI :
					line += "#"
				branchI:
					line +="*"
					
		print (line)

func coords_check(cell: Vector2i) -> bool:
	if (cell.x >= 0 and cell.x <grid_width and
		cell.y >= 0 and cell.y <grid_height):
		return true
	else: 
		return false

func cell_check(cell: Vector2i) -> bool:
	if coords_check(cell) == true:
		if grid[cell.y][cell.x] == empty:
			return true
	return false

func get_cell_neighbors(cell: Vector2i) -> Array[Vector2i]:
	var neighbors : Array[Vector2i] =[]
	var directions : Array[Vector2i] = [
		Vector2i(1,0),
		Vector2i(-1,0),
		Vector2i(0,1),
		Vector2i(0,-1)
	]
	
	for direction in directions:
		var neighbor=cell+direction
		if cell_check(neighbor) or neighbor== end_cell:
			neighbors.append(neighbor)
	
	return neighbors

func distance_to_end(cell: Vector2i) -> int:
	return abs(cell.x-end_cell.x) + abs(cell.y-end_cell.y)

@export_range(0,10) var min_turns : int= 5
@export_range(0,10) var max_turns : int= 7
@export_range(0,100) var turn_chance : int = 25
var steps_since_turn: int = 0 

@export var auto_set_turns: bool = true
@export var steps_between_turns: int = 3

@export_range(1,5) var branch_rooms: int = 3
@export_range(1,5) var branch_length: int = 3
@export_range(1,5) var min_branch_distance: int = 1

func calculate_max_turns() -> int:
	var distance: int = distance_to_end(start_cell)
	return int(distance / steps_between_turns)

func generate_path() -> Array[Vector2i]:
	if auto_set_turns :
		max_turns=calculate_max_turns()
		min_turns=max_turns/2 + 1
		
	var turns_used: int = 0
	var last_dir : Vector2i = Vector2i.ZERO
	
	var path: Array[Vector2i]= []
	var tried_moves: Dictionary = {}
	path.append(start_cell)
	var current= start_cell
	
	while current!=end_cell:
		last_dir = Vector2i.ZERO
		if path.size()>=2:
			last_dir= path[path.size()-1] - path[path.size()-2]
		
		if not tried_moves.has(current):
			tried_moves[current]=[]
			
		var valid_neighbors: Array[Vector2i]= []
		
		for neighbor in get_cell_neighbors(current):
			if not path.has(neighbor) and not tried_moves[current].has(neighbor):
				valid_neighbors.append(neighbor)
				
		var best_moves: Array[Vector2i] = []
		var alternate_moves: Array[Vector2i]= []
		
		var best_distance: int = 99999
		
		for neighbor in valid_neighbors:
			var distance=distance_to_end(neighbor)
			if distance < best_distance:
				best_distance=distance
		
		for neighbor in valid_neighbors:
			var move_dir: Vector2i= neighbor - current 
			var distance: int = distance_to_end(neighbor)
			
			if last_dir!=Vector2i.ZERO and move_dir == last_dir and distance == best_distance:
				best_moves.append(neighbor)
			elif distance == best_distance and last_dir == Vector2i.ZERO:
				best_moves.append(neighbor)
			elif distance<=distance_to_end(current):
				alternate_moves.append(neighbor)
		
		if (best_moves.is_empty() and not valid_neighbors.is_empty()):
			for neighbor in valid_neighbors:
				if distance_to_end(neighbor) == best_distance:
					best_moves.append(neighbor)
					alternate_moves.erase(neighbor)
		
		if (valid_neighbors.is_empty() and path.size()==1):
			return []
		elif (valid_neighbors.is_empty() and path.size()>1):
			path.pop_back()
			current=path.back()
		else:
			
			var chosen_neighbor: Vector2i
			
			if not alternate_moves.is_empty() and turns_used <max_turns:
				if turns_used< min_turns and steps_since_turn>=steps_between_turns:
					chosen_neighbor=alternate_moves.pick_random()
					turns_used+=1
					steps_since_turn=0
					print("Turn ", turns_used, " at ", current, " -> ", chosen_neighbor)
				elif steps_since_turn>=steps_between_turns and randi_range(1,100) <= turn_chance:
					chosen_neighbor = alternate_moves.pick_random()
					turns_used+=1
					steps_since_turn=0
					print("Turn ", turns_used, " at ", current, " -> ", chosen_neighbor)
				else :
					chosen_neighbor= best_moves.pick_random()
			else :
				chosen_neighbor = best_moves.pick_random()
			
			tried_moves[current].append(chosen_neighbor)
			path.append(chosen_neighbor)
			current= chosen_neighbor
			steps_since_turn+=1
	
	print("The Path:", path)
	return path

func generate_branches(generated_path: Array[Vector2i]) -> Array[Vector2i] :
	var branch_cells: Array[Vector2i] = []
	var branch_origins: Array[Vector2i] = []
	var possible_starts = generated_path.duplicate()
	possible_starts.shuffle()
	
	var branches_made: int = 0
	
	for branch_start in possible_starts:
		if branches_made >= branch_rooms:
			break;
		if branch_start==start_cell or branch_start==end_cell:
			continue;
			
		var too_close: bool = false
		
		for branch_cell in branch_cells:
			var distance = abs(branch_start.x-branch_cell.x) + abs(branch_start.y-branch_cell.y)
			if distance <= min_branch_distance:
				too_close=true
				break;
		if not too_close:
			for branch in branch_origins:
				var distance = abs(branch_start.x-branch.x) + abs(branch_start.y-branch.y)
				if distance <= min_branch_distance:
					too_close=true
					break;
		if too_close:
			continue
		var current_branch: Array[Vector2i] = []
		var current_cell: Vector2i = branch_start
		
		for i in range(branch_length):
			var neighbors=get_cell_neighbors(current_cell)
			neighbors.shuffle()
			
			var next_cell: Vector2i = Vector2i(-1,-1)

			for neighbor in neighbors:
				if cell_check(neighbor) and neighbor!=end_cell:
					next_cell=neighbor
					break;
			
			if next_cell== Vector2i(-1,-1):
				break;
			
			grid[next_cell.y][next_cell.x]= branchI
			current_branch.append(next_cell)
			branch_cells.append(next_cell)
			
			current_cell=next_cell
		if not current_branch.is_empty():
			connect_rooms(branch_start,current_branch[0])
			
			for i in range(current_branch.size()-1):
				connect_rooms(current_branch[i],current_branch[i+1])
			
			branches_made+=1
			branch_origins.append(branch_start)
			print("Branch from ", branch_start, ": ", current_branch)
	return branch_cells

func get_first_marker(room: Vector2i, room2: Vector2i) -> String:
	
	var direction = room2 - room
	match direction:
		Vector2i(1,0):
			return "EastH"
		Vector2i(-1,0):
			return "WestH"
		Vector2i(0,1):
			return "SouthH"
		Vector2i(0,-1): 
			return "NorthH"
		_:
			push_error("Not Valid direction") 
			return ""
	
func get_opposite_marker(direction: String) -> String:
	match direction:
		"EastH":
			return "WestH"
		"WestH":
			return "EastH"
		"NorthH":
			return "SouthH"
		"SouthH": 
			return "NorthH"
		_:
			push_error("Not Valid direction") 
			return ""

func is_room(cell:Vector2i) -> bool:
	if not coords_check(cell):
		return false
	return grid[cell.y][cell.x] != empty

func get_required_door(cell: Vector2i) -> String:
	var required_doors=""
	if not room_connections.has(cell):
		return required_doors
	var directions: Array[Vector2i] = [
		Vector2i(0,-1),
		Vector2i(1,0),
		Vector2i(0,1),
		Vector2i(-1,0)
	]
	for direction in directions:
		var neighbor = cell + direction
		if room_connections[cell].has(neighbor):
			match direction:
				Vector2i(1,0):
					required_doors+="E"
				Vector2i(-1,0):
					required_doors+="W"
				Vector2i(0,1):
					required_doors+="S"
				Vector2i(0,-1): 
					required_doors+="N"
				_:
					push_error("Connected rooms aren't next to each other") 
	return required_doors

var room_connections: Dictionary = {}
var spawned_rooms: Dictionary = {}
var positioned_rooms: Dictionary = {}
var room_parents: Dictionary = {}
var room_collision_cache: Dictionary = {}

func connect_rooms(a: Vector2i, b: Vector2i) -> void:
	if not room_connections.has(a):
		room_connections[a]=[]
	if not room_connections.has(b):
		room_connections[b]=[]
	room_connections[a].append(b)
	room_connections[b].append(a)

func get_room_path(size: String, doors: String, variation: int) -> String:
	return "res://scenes/rooms/" + size + "/" + doors + "/room_" + size + "_" + doors + "_" + str(variation)  + ".tscn"

func get_hallway_path(type: String, hallway_name: String) -> String :
	return "res://scenes/hallways/" + type + "/" + hallway_name + ".tscn"

func load_room(size: String, doors: String, variation: int) -> PackedScene:
	var path=get_room_path(size,doors,variation)
	var room_scene = load(path) as PackedScene
	
	if room_scene == null:
		push_error("invalid path")
		return null
	return room_scene

func load_hallway(type: String, hallway_name: String) -> PackedScene:
	var Hpath= get_hallway_path(type,hallway_name)
	var hallway_scene = load(Hpath) as PackedScene
	
	if hallway_scene == null:
		push_error("invalid hallway path")
		return null
	return hallway_scene

func generate_rooms() -> void:
	for y in range(grid_height):
		for x in range(grid_width):
			var cell=Vector2i(x,y)
			if not is_room(cell):
				continue
			var doors = get_required_door(cell)
			var room_scene = load_room("small", doors, 1)
			if room_scene == null:
				continue
			var room_instance=room_scene.instantiate()
			add_child(room_instance)
			spawned_rooms[cell]=room_instance

func position_neighbor(current_room, neighbor_room, current_cell, neighbor_cell, extra_offset: Vector2i = Vector2i.ZERO) -> bool:
	var direction = neighbor_cell - current_cell
	var movement = Vector2(direction) * TILE_SIZE
	var first_marker = get_first_marker(current_cell,neighbor_cell)
	var second_marker = get_opposite_marker(first_marker)

	var first_door = current_room.get_door(first_marker)
	var second_door = neighbor_room.get_door(second_marker)
	if first_door == null or second_door == null:
		push_error("marker did NOT load")
		return false

	var target_pos = first_door.global_position + movement

	match first_marker:
		"EastH":
			neighbor_room.global_position.x= current_room.global_position.x + (current_room.room_width + EXTRA_HALLWAY_LENGTH + 1) * TILE_SIZE
			neighbor_room.global_position.y+= target_pos.y - second_door.global_position.y
		"WestH":
			neighbor_room.global_position.x= current_room.global_position.x - (neighbor_room.room_width + EXTRA_HALLWAY_LENGTH + 1) * TILE_SIZE
			neighbor_room.global_position.y+= target_pos.y - second_door.global_position.y
		"NorthH":
			neighbor_room.global_position.y= current_room.global_position.y - (neighbor_room.room_height + EXTRA_HALLWAY_LENGTH + 1)* TILE_SIZE
			neighbor_room.global_position.x+= target_pos.x - second_door.global_position.x
		"SouthH":
			neighbor_room.global_position.y= current_room.global_position.y + (current_room.room_height + EXTRA_HALLWAY_LENGTH + 1) * TILE_SIZE
			neighbor_room.global_position.x+= target_pos.x - second_door.global_position.x
		_:
			push_error("invalid marker")
			return false
	
	print("Door alignment difference: ", second_door.global_position - target_pos)
	var base_position = neighbor_room.global_position + Vector2(extra_offset) * TILE_SIZE
	var axis_direction: int
	match first_marker:
		"EastH":
			axis_direction = 1
		"WestH":
			axis_direction = -1
		"NorthH":
			axis_direction = -1
		"SouthH":
			axis_direction = 1

	for radius in range(MAX_ROOM_DISPLACEMENT + 1):
		var offsets: Array[Vector2i] = []

		for y in range(-radius, radius + 1):
			var horizontal_distance= radius - abs(y)

			if horizontal_distance==0:
				offsets.append(Vector2i(0, y))
			else:
				offsets.append(Vector2i(horizontal_distance, y))
				offsets.append(Vector2i(-horizontal_distance, y))

		var perpendicular_offsets: Array[Vector2i] = []
		var forward_offsets: Array[Vector2i] = []
		var backward_offsets: Array[Vector2i] = []

		for offset in offsets:
			var axis_offset: int

			if first_marker== "EastH" or first_marker == "WestH":
				axis_offset= offset.x
			else:
				axis_offset= offset.y

			if axis_offset == 0:
				perpendicular_offsets.append(offset)
			elif axis_offset * axis_direction > 0:
				forward_offsets.append(offset)
			else:
				backward_offsets.append(offset)

		var ordered_offsets: Array[Vector2i] = []
		ordered_offsets.append_array(perpendicular_offsets)
		ordered_offsets.append_array(forward_offsets)
		ordered_offsets.append_array(backward_offsets)

		for offset in ordered_offsets:
			var perpendicular_offset: int

			if first_marker == "EastH" or first_marker == "WestH":
				perpendicular_offset= offset.y
			else:
				perpendicular_offset= offset.x

			if perpendicular_offset!= 0 and abs(perpendicular_offset) < MIN_DIAGONAL_OFFSET:
				continue

			neighbor_room.global_position = base_position + Vector2(offset) * TILE_SIZE
			if not room_collides_with_placed(neighbor_room, neighbor_cell):
				print(
					"Placed Room ", neighbor_cell,
					" relative to", current_cell,
					" with offset: ", offset
				)
				return true

	print("Failed to place room: ", neighbor_cell)
	print("Parent room: ", current_cell)
	print("Parent position: ", current_room.global_position)
	print("Last attemped position: ", neighbor_room.global_position)
	push_error("No valid position for room: " + str(neighbor_cell))
	return false
	
func position_rooms() -> void:
	positioned_rooms.clear()
	room_parents.clear()
	
	var to_visit: Array[Vector2i] = [start_cell]
	positioned_rooms[start_cell]= true
	while not to_visit.is_empty():
		var current_cell= to_visit.pop_front()
		var current_room = spawned_rooms[current_cell]
		var neighbors = room_connections[current_cell]
		for neighbor_cell in neighbors:
			if not positioned_rooms.has(neighbor_cell):
				var neighbor_room = spawned_rooms[neighbor_cell]
				room_parents[neighbor_cell]= current_cell
				if position_neighbor(current_room, neighbor_room, current_cell, neighbor_cell):
					positioned_rooms[neighbor_cell]= true
					to_visit.append(neighbor_cell)

func retry_failed_room_placements() -> void:
	var retry_offsets: Array[Vector2i] = []

	for distance in range(1, 4):
		retry_offsets.append(Vector2i(distance, 0))
		retry_offsets.append(Vector2i(-distance, 0))
		retry_offsets.append(Vector2i(0, distance))
		retry_offsets.append(Vector2i(0, -distance))

	var made_progress = true

	while made_progress:
		made_progress = false
		var positioned_cells = positioned_rooms.keys()

		for parent_cell in positioned_cells:
			for neighbor_cell in room_connections[parent_cell]:
				if positioned_rooms.has(neighbor_cell):
					continue

				if not room_parents.has(neighbor_cell):
					room_parents[neighbor_cell] = parent_cell

				if room_parents[neighbor_cell] != parent_cell:
					continue

				var parent_room = spawned_rooms[parent_cell]
				var neighbor_room = spawned_rooms[neighbor_cell]

				for offset in retry_offsets:
					neighbor_room.global_position = Vector2.ZERO

					if position_neighbor(
						parent_room,
						neighbor_room,
						parent_cell,
						neighbor_cell,
						offset
					):
						positioned_rooms[neighbor_cell] = true
						made_progress = true

						print(
							"Retry placed room ",
							neighbor_cell,
							" relative to ",
							parent_cell,
							" with extra offset: ",
							offset
						)

						break

func debug_room_collision_data(room) -> Array[PackedVector2Array]:
	if not room_collision_cache.has(room):
		var tilemap = room.get_node("tilemap")
		var local_polygons: Array[PackedVector2Array] = []

		for cell in tilemap.get_used_cells():
			var tile_data = tilemap.get_cell_tile_data(cell)
			if tile_data == null:
				continue

			var polygon_count = tile_data.get_collision_polygons_count(0)

			for polygon_index in range(polygon_count):
				var points = tile_data.get_collision_polygon_points(0, polygon_index)
				var cell_position = tilemap.map_to_local(cell)
				var local_polygon: PackedVector2Array = []

				for point in points:
					var world_point = tilemap.to_global(cell_position + point)
					local_polygon.append(room.to_local(world_point))

				local_polygons.append(local_polygon)

		room_collision_cache[room] = local_polygons

	var world_polygons: Array[PackedVector2Array] = []

	for local_polygon in room_collision_cache[room]:
		var world_polygon: PackedVector2Array = []

		for point in local_polygon:
			world_polygon.append(room.to_global(point))

		world_polygons.append(world_polygon)

	return world_polygons


func polygons_overlap(poly_a: PackedVector2Array, poly_b: PackedVector2Array) -> bool:
	var intersection = Geometry2D.intersect_polygons(poly_a, poly_b)
	return not intersection.is_empty()
	
func rooms_overlap(room_a,room_b) -> bool:
	var polygons_a = debug_room_collision_data(room_a)
	var polygons_b = debug_room_collision_data(room_b)
	
	for poly_a in polygons_a:
		for poly_b in polygons_b:
			if polygons_overlap(poly_a,poly_b):
				return true
	return false

func room_collides_with_placed(candidate_room, ignored_cell: Vector2i) -> bool:
	for cell in positioned_rooms:
		if cell== ignored_cell:
			continue
		var other_room = spawned_rooms[cell]
		if rooms_overlap(candidate_room,other_room):
			if ignored_cell == Vector2i(4,5):
				print(
					"Room (4,5) at ", candidate_room.global_position,
					" overlaps room", cell,
					" at ", other_room.global_position
				)
			return true
	return false

func test_one_hallway() -> Array[Dictionary]:
	var failed_connections: Array[Dictionary] = []

	for cell in room_connections:
		for neighbor_cell in room_connections[cell]:

			if cell >= neighbor_cell:
				continue

			if not positioned_rooms.has(cell) or not positioned_rooms.has(neighbor_cell):
				failed_connections.append({
					"a": cell,
					"b": neighbor_cell,
					"reason": "room_not_placed"
				})

				push_warning(
					"Connection " + str(cell) + " -> " + str(neighbor_cell)
					+ " skipped: one or both rooms were not placed."
				)
				continue

			var room_a = spawned_rooms[cell]
			var room_b = spawned_rooms[neighbor_cell]

			var door_a_name = get_first_marker(cell, neighbor_cell)
			var door_b_name = get_opposite_marker(door_a_name)

			var door_a = room_a.get_door(door_a_name)
			var door_b = room_b.get_door(door_b_name)
			

			var start = generated_hallways.local_to_map(
				generated_hallways.to_local(door_a.global_position)
			)

			var finish = generated_hallways.local_to_map(
				generated_hallways.to_local(door_b.global_position)
			)
			print("Connection: ", cell, " -> ", neighbor_cell)
			print("Start: ", start, " Finish: ", finish)
			print("Manhattan distance: ", abs(start.x - finish.x) + abs(start.y - finish.y))
			print("\nTesting connection: ", cell, " -> ", neighbor_cell)
			print("Start door: ", door_a_name)
			print("End door: ", door_b_name)

			var path = find_hallway_path(
				start,
				finish,
				door_a_name,
				door_b_name
			)
			
			if not path.is_empty() and path.size() > abs(start.x-finish.x) + abs(start.y-finish.y) + 12:
				print ("\n--- LONG PATH DIAGNOSTIC ---")
				print("Connection: ", cell, " -> ", neighbor_cell)
				print("Start door: ", get_first_marker(cell, neighbor_cell))
				print("End door: ", get_opposite_marker(get_first_marker(cell, neighbor_cell)))
				print("Room A position: ", room_a.global_position)
				print("Room B position: ", room_b.global_position)
				print("Door A position: ", door_a.global_position)
				print("Door B position: ", door_b.global_position)
				print("Start tile: ", start)
				print("Finish tile: ", finish)
				print("Path length: ", path.size())

			var distance = (
				abs(start.x - finish.x)
				+ abs(start.y - finish.y)
			)

			var max_path_length = distance + 4

			var failure_reason = ""

			if path.is_empty():
				failure_reason = "no_path_found"
			elif path.size() > max_path_length:
				failure_reason = "path_too_long"

			if failure_reason != "":
				failed_connections.append({
					"a": cell,
					"b": neighbor_cell,
					"door_a": door_a_name,
					"door_b": door_b_name,
					"start": start,
					"finish": finish,
					"path_length": path.size(),
					"max_path_length": max_path_length,
					"reason": failure_reason
				})

				push_warning(
					"Invalid hallway: " + str(cell) + " -> "
					+ str(neighbor_cell) + " | Reason: "
					+ failure_reason
				)

			print("Start: ", start, " Finish: ", finish)
			print("Path: ", path)
			print("Path length: ", path.size())
			print("Maximum allowed length: ", max_path_length)

	return failed_connections
				

func generate_hallway_floors() -> void:
	var hallway_paths: Array = []

	for cell in room_connections:
		for neighbor_cell in room_connections[cell]:
			if cell >= neighbor_cell:
				continue

			if not positioned_rooms.has(cell) or not positioned_rooms.has(neighbor_cell):
				push_error("Cannot generate hallway: room not positioned lol")
				return

			var room_a = spawned_rooms[cell]
			var room_b = spawned_rooms[neighbor_cell]

			var door_a_name = get_first_marker(cell, neighbor_cell)
			var door_b_name = get_opposite_marker(door_a_name)

			var door_a = room_a.get_door(door_a_name)
			var door_b = room_b.get_door(door_b_name)

			var start = generated_hallways.local_to_map(
				generated_hallways.to_local(door_a.global_position)
			)

			var finish = generated_hallways.local_to_map(
				generated_hallways.to_local(door_b.global_position)
			)
			
			var start_local = generated_hallways.to_local(door_a.global_position)
			var finish_local = generated_hallways.to_local(door_b.global_position)
			print("START DOOR: ", door_a.global_position)
			print("START OFFSET: ", start_local - generated_hallways.map_to_local(start))
			
			print ("END DOOR: ", door_b.global_position)
			print("END OFFSET: ", finish_local - generated_hallways.map_to_local(finish))
			
			print("START MARKER LOCAL: ", door_a.position)
			print("END MARKER LOCAL: ", door_b.position)
			print("START ROOM: ", door_a.get_parent().name)
			print("END ROOM: ", door_b.get_parent().name)
			
			print("START ROOM GLOBAL: ", door_a.get_parent().global_position)
			print("END ROOM GLOBAL: ", door_b.get_parent().global_position)

			var path = find_hallway_path(
				start,
				finish,
				door_a_name,
				door_b_name
			)
			
			if not path.is_empty():
				for i in range(path.size()):
					print("Path[",i,"]: ", path[i])

			if path.is_empty():
				push_error("Cannot generate hallway: path not found")
				return

			hallway_paths.append({
				"path": path,
				"direction": neighbor_cell - cell
			})

	generated_hallways.clear()

	for hallway in hallway_paths:
		for hallway_cell in hallway["path"]:
			generated_hallways.set_cell(
				hallway_cell,
				HALLWAY_SOURCE_ID,
				HALLWAY_FLOOR
			)

	var floor_cells: Dictionary = {}

	for hallway in hallway_paths:
		for hallway_cell in hallway["path"]:
			floor_cells[hallway_cell] = true

	for hallway in hallway_paths:
		var path: Array = hallway["path"]
		var connection_direction: Vector2i = hallway["direction"]

		for i in range(path.size()):
			var current: Vector2i = path[i]

			var direction_before := Vector2i.ZERO
			var direction_after := Vector2i.ZERO

			if i > 0:
				direction_before = current - path[i - 1]

			if i < path.size() - 1:
				direction_after = path[i + 1] - current

			if path.size() == 1:
				direction_before = connection_direction
				direction_after = connection_direction

			for direction in [direction_before, direction_after]:

				if direction == Vector2i.ZERO:
					continue

				if direction.x != 0:
					var upper_wall = current + Vector2i.UP
					var lower_wall = current + Vector2i.DOWN

					if not floor_cells.has(upper_wall):
						place_hallway_wall(upper_wall, Vector2i.UP)

					if not floor_cells.has(lower_wall):
						place_hallway_wall(lower_wall, Vector2i.DOWN)

				elif direction.y != 0:
					var left_wall = current + Vector2i.LEFT
					var right_wall = current + Vector2i.RIGHT

					if not floor_cells.has(left_wall):
						place_hallway_wall(left_wall, Vector2i.LEFT)

					if not floor_cells.has(right_wall):
						place_hallway_wall(right_wall, Vector2i.RIGHT)

	for hallway in hallway_paths:
		var path: Array = hallway["path"]

		for i in range(1, path.size() - 1):
			var current: Vector2i = path[i]

			var direction_before = current - path[i - 1]
			var direction_after = path[i + 1] - current

			if direction_before == direction_after:
				continue

			var corner_offset = direction_before - direction_after
			var corner_cell = current + corner_offset

			match corner_offset:
				Vector2i(1, -1):
					generated_hallways.set_cell(
						corner_cell, HALLWAY_SOURCE_ID,
						CORNER_DOWN_LEFT
					)

				Vector2i(-1, -1):
					generated_hallways.set_cell(
						corner_cell, HALLWAY_SOURCE_ID,
						CORNER_DOWN_RIGHT
					)

				Vector2i(1, 1):
					generated_hallways.set_cell(
						corner_cell, HALLWAY_SOURCE_ID,
						CORNER_UP_LEFT
					)

				Vector2i(-1, 1):
					generated_hallways.set_cell(
						corner_cell, HALLWAY_SOURCE_ID,
						CORNER_UP_RIGHT
					)

			var inside_corner_cell = current - corner_offset

			match corner_offset:
				Vector2i(1, -1):
					place_hallway_corner(
						inside_corner_cell,
						CORNER_TURN_DOWN_LEFT
					)

				Vector2i(-1, -1):
					place_hallway_corner(
						inside_corner_cell,
						CORNER_TURN_DOWN_RIGHT
					)

				Vector2i(1, 1):
					place_hallway_corner(
						inside_corner_cell,
						CORNER_TURN_UP_LEFT
					)

				Vector2i(-1, 1):
					place_hallway_corner(
						inside_corner_cell,
						CORNER_TURN_UP_RIGHT
					)

	print("Generated ", hallway_paths.size(), " hallways")

func place_hallway_wall(cell:Vector2i, direction: Vector2i) -> void:
	var wall = HALLWAY_WALLS.pick_random()
	var alternative :=0
	match direction:
		Vector2i.LEFT:
			alternative = TileSetAtlasSource.TRANSFORM_FLIP_H
		Vector2i.RIGHT:
			alternative = 0
		Vector2i.UP:
			alternative = (
				TileSetAtlasSource.TRANSFORM_TRANSPOSE 
				| TileSetAtlasSource.TRANSFORM_FLIP_V
			)
		Vector2i.DOWN:
			alternative = TileSetAtlasSource.TRANSFORM_TRANSPOSE
	
	generated_hallways.set_cell(
		cell, HALLWAY_SOURCE_ID,
		wall, alternative
	)
	
func place_hallway_corner(cell:Vector2i, corner_tiles: Array[Vector2i]) -> void:
	var corner = corner_tiles.pick_random()
	
	generated_hallways.set_cell(
		cell,
		HALLWAY_SOURCE_ID,
		corner
	)

func find_hallway_path(
	start_cell: Vector2i,
	end_cell: Vector2i,
	start_door: String,
	end_door: String
	) -> Array[Vector2i]:

	var solid_cells: Dictionary = {}
	var min_cell = start_cell
	var max_cell = start_cell

	for room_cell in positioned_rooms:
		var room = spawned_rooms[room_cell]
		var world_polygons = debug_room_collision_data(room)

		for world_polygon in world_polygons:
			if world_polygon.size() < 3:
				continue

			var hallway_polygon: PackedVector2Array = []

			for point in world_polygon:
				hallway_polygon.append(generated_hallways.to_local(point))

			var min_x = hallway_polygon[0].x
			var max_x = hallway_polygon[0].x
			var min_y = hallway_polygon[0].y
			var max_y = hallway_polygon[0].y

			for point in hallway_polygon:
				min_x = minf(min_x, point.x)
				max_x = maxf(max_x, point.x)
				min_y = minf(min_y, point.y)
				max_y = maxf(max_y, point.y)

			var min_tile = generated_hallways.local_to_map(Vector2(min_x, min_y))
			var max_tile = generated_hallways.local_to_map(Vector2(max_x, max_y))

			for y in range(min_tile.y, max_tile.y + 1):
				for x in range(min_tile.x, max_tile.x + 1):
					var hallway_cell = Vector2i(x, y)
					var tile_center = generated_hallways.map_to_local(hallway_cell)

					if polygon_intersects_tile(hallway_polygon, tile_center):
						solid_cells[hallway_cell] = true

					min_cell.x = mini(min_cell.x, hallway_cell.x)
					min_cell.y = mini(min_cell.y, hallway_cell.y)
					max_cell.x = maxi(max_cell.x, hallway_cell.x)
					max_cell.y = maxi(max_cell.y, hallway_cell.y)

	var door_directions = {
		"NorthH": Vector2i(0, -1),
		"SouthH": Vector2i(0, 1),
		"EastH": Vector2i(1, 0),
		"WestH": Vector2i(-1, 0)
	}

	var start_outside = start_cell + door_directions[start_door]
	var end_outside = end_cell + door_directions[end_door]
	if start_cell == end_cell:
		if door_directions[start_door] == - door_directions[end_door]:
			return [start_cell]
		return []
	
	var start_direction = start_outside - start_cell
	var end_direction = end_cell - end_outside

	var directions: Array[Vector2i] = [
		Vector2i(1, 0),
		Vector2i(-1, 0),
		Vector2i(0, 1),
		Vector2i(0, -1)
	]

	var search_min = min_cell - Vector2i(10, 10)
	var search_max = max_cell + Vector2i(10, 10)

	for max_turns_allowed in range(3):

		var states: Array[Dictionary] = []
		var visited: Dictionary = {}

		states.append({
			"cell": start_cell,
			"direction": Vector2i.ZERO,
			"turns": 0,
			"straight": 0,
			"parent": -1
		})

		var start_key = str(start_cell, "|", Vector2i.ZERO, "|0|0")
		visited[start_key] = true

		var queue_index = 0

		while queue_index < states.size():

			var current_index = queue_index
			var current_state = states[current_index]
			queue_index += 1

			var current_cell: Vector2i = current_state["cell"]
			var current_direction: Vector2i = current_state["direction"]
			var turns_used: int = current_state["turns"]
			var straight_steps: int = current_state["straight"]

			for direction in directions:

				if current_cell == start_cell and direction != start_direction:
					continue

				if current_cell == end_outside and direction != end_direction:
					continue

				var next_turns = turns_used
				var next_straight = straight_steps

				if current_direction == Vector2i.ZERO:
					next_straight = 1

				elif direction != current_direction:
					if turns_used >= max_turns_allowed:
						continue

					if straight_steps < 2 and current_cell != start_outside and current_cell != end_outside:
						continue

					next_turns += 1
					next_straight = 1

				else:
					next_straight = mini(straight_steps + 1, 2)

				var next_cell = current_cell + direction

				if next_cell.x < search_min.x or next_cell.x > search_max.x:
					continue

				if next_cell.y < search_min.y or next_cell.y > search_max.y:
					continue

				if next_cell == end_cell:

					if current_cell != end_outside:
						continue

					if direction != end_direction:
						continue

					var found_path: Array[Vector2i] = [end_cell]
					var parent_index = current_index

					while parent_index != -1:
						found_path.append(states[parent_index]["cell"])
						parent_index = states[parent_index]["parent"]

					found_path.reverse()
					return found_path

				if next_cell == end_outside and direction != end_direction:
					continue

				if solid_cells.has(next_cell):
					if next_cell != start_outside and next_cell != end_outside:
						continue

				var state_key = str(
					next_cell, "|",
					direction, "|",
					next_turns, "|",
					next_straight
				)

				if visited.has(state_key):
					continue

				visited[state_key] = true

				states.append({
					"cell": next_cell,
					"direction": direction,
					"turns": next_turns,
					"straight": next_straight,
					"parent": current_index
				})

	print("\nFAILED PATH")
	print("Start is blocked: ", solid_cells.has(start_cell))
	print("End is blocked: ", solid_cells.has(end_cell))
	print("Start outside is blocked: ", solid_cells.has(start_outside))
	print("End outside is blocked: ", solid_cells.has(end_outside))

	print("\n--- LOCAL OBSTACLE MAP ---")

	var debug_min_x = mini(start_cell.x, end_cell.x) - 5
	var debug_max_x = maxi(start_cell.x, end_cell.x) + 5
	var debug_min_y = mini(start_cell.y, end_cell.y) - 5
	var debug_max_y = maxi(start_cell.y, end_cell.y) + 5

	for y in range(debug_min_y, debug_max_y + 1):
		var line = ""

		for x in range(debug_min_x, debug_max_x + 1):
			var cell = Vector2i(x, y)

			if cell == start_cell:
				line += "S"
			elif cell == end_cell:
				line += "E"
			elif solid_cells.has(cell):
				line += "#"
			else:
				line += "."

		print(line)

	return []

func polygon_intersects_tile(polygon: PackedVector2Array, tile_center: Vector2) -> bool:
	var half_tile = Vector2(TILE_SIZE, TILE_SIZE) / 2.0

	var tile_polygon: PackedVector2Array = [
		tile_center+ Vector2(-half_tile.x, -half_tile.y),
		tile_center+ Vector2(half_tile.x, -half_tile.y),
		tile_center+ Vector2(half_tile.x, half_tile.y),
		tile_center+ Vector2(-half_tile.x, half_tile.y)
	]

	return not Geometry2D.intersect_polygons(polygon, tile_polygon).is_empty()

func get_room_descendants(parent_cell: Vector2i) -> Array[Vector2i]:
	var descendants: Array[Vector2i] = []
	var to_check: Array[Vector2i] = [parent_cell]

	while not to_check.is_empty():
		var current_cell= to_check.pop_front()

		for child_cell in room_parents:
			if room_parents[child_cell]== current_cell:
				descendants.append(child_cell)
				to_check.append(child_cell)

	return descendants

func room_group_collides(moving_cells: Array[Vector2i]) -> bool:
	for cell in moving_cells:
		var room = spawned_rooms[cell]

		for other_cell in positioned_rooms:
			if moving_cells.has(other_cell):
				continue

			var other_room = spawned_rooms[other_cell]

			if rooms_overlap(room, other_room):
				return true

	return false

func try_fix_connection(cell: Vector2i, neighbor_cell: Vector2i) -> bool:
	var room_a = spawned_rooms[cell]
	var room_b = spawned_rooms[neighbor_cell]

	var door_a_name = get_first_marker(cell, neighbor_cell)
	var door_b_name = get_opposite_marker(door_a_name)

	var door_a = room_a.get_door(door_a_name)
	var door_b = room_b.get_door(door_b_name)

	var start = generated_hallways.local_to_map(
		generated_hallways.to_local(door_a.global_position)
	)

	var finish = generated_hallways.local_to_map(
		generated_hallways.to_local(door_b.global_position)
	)

	var distance = abs(start.x - finish.x) + abs(start.y - finish.y)
	var max_path_length = distance + 12
	var path = find_hallway_path(start, finish, door_a_name, door_b_name)

	if not path.is_empty() and path.size() <= max_path_length:
		return true

	var direction = neighbor_cell - cell
	var moving_cell = neighbor_cell
	var movement_direction = direction

	if room_parents.has(cell) and room_parents[cell] == neighbor_cell:
		moving_cell = cell
		movement_direction = -direction

	var moving_cells: Array[Vector2i] = [moving_cell]
	moving_cells.append_array(get_room_descendants(moving_cell))

	var original_positions: Dictionary = {}

	for moving_cell_id in moving_cells:
		original_positions[moving_cell_id] = spawned_rooms[moving_cell_id].global_position

	var moving_door
	var fixed_door

	if moving_cell == neighbor_cell:
		moving_door = room_b.get_door(door_b_name)
		fixed_door = room_a.get_door(door_a_name)
	else:
		moving_door = room_a.get_door(door_a_name)
		fixed_door = room_b.get_door(door_b_name)

	var alignment_direction = Vector2i.ZERO
	var alignment_difference: float

	if door_a_name == "EastH" or door_a_name == "WestH":
		alignment_difference = fixed_door.global_position.y - moving_door.global_position.y
		alignment_direction = Vector2i(0, signi(alignment_difference))
	else:
		alignment_difference = fixed_door.global_position.x - moving_door.global_position.x
		alignment_direction = Vector2i(signi(alignment_difference), 0)

	var alignment_steps = min(
		roundi(abs(alignment_difference) / TILE_SIZE),
		MAX_ROOM_DISPLACEMENT
	)

	var perpendicular_directions: Array[Vector2i] = []

	if alignment_direction != Vector2i.ZERO:
		perpendicular_directions.append(alignment_direction)
		perpendicular_directions.append(-alignment_direction)
	else:
		perpendicular_directions.append(Vector2i.ZERO)

	var connection_directions: Array[Vector2i] = [
		-movement_direction,
		movement_direction
	]

	var best_offset = Vector2i.ZERO
	var best_path_length = 999999

	for total_movement in range(MAX_ROOM_DISPLACEMENT * 2 + 1):

		var tested_offsets: Dictionary = {}
		best_path_length = 999999

		for perpendicular_direction in perpendicular_directions:

			var perpendicular_steps = alignment_steps

			if perpendicular_direction == -alignment_direction and alignment_direction != Vector2i.ZERO:
				perpendicular_steps = MAX_ROOM_DISPLACEMENT

			for perpendicular_attempt in range(mini(perpendicular_steps, total_movement) + 1):

				var connection_moves = total_movement - perpendicular_attempt

				if connection_moves > MAX_ROOM_DISPLACEMENT:
					continue

				for connection_direction in connection_directions:

					var candidate_offset = (
						perpendicular_direction * perpendicular_attempt
						+ connection_direction * connection_moves
					)

					if tested_offsets.has(candidate_offset):
						continue

					tested_offsets[candidate_offset] = true

					for moving_cell_id in moving_cells:
						spawned_rooms[moving_cell_id].global_position = (
							original_positions[moving_cell_id]
							+ Vector2(candidate_offset) * TILE_SIZE
						)

					if room_group_collides(moving_cells):
						continue

					door_a = room_a.get_door(door_a_name)
					door_b = room_b.get_door(door_b_name)

					start = generated_hallways.local_to_map(
						generated_hallways.to_local(door_a.global_position)
					)

					finish = generated_hallways.local_to_map(
						generated_hallways.to_local(door_b.global_position)
					)

					distance = abs(start.x - finish.x) + abs(start.y - finish.y)
					max_path_length = distance + 12

					path = find_hallway_path(
						start,
						finish,
						door_a_name,
						door_b_name
					)

					if not path.is_empty() and path.size() <= max_path_length:
						if path.size() < best_path_length:
							best_path_length = path.size()
							best_offset = candidate_offset

		if best_path_length != 999999:
			for moving_cell_id in moving_cells:
				spawned_rooms[moving_cell_id].global_position = (
					original_positions[moving_cell_id]
					+ Vector2(best_offset) * TILE_SIZE
				)

			print(
				"Fixed connection: ", cell, " -> ", neighbor_cell,
				" | Movement: ", best_offset,
				" | Total tiles: ", total_movement,
				" | Path length: ", best_path_length
			)

			return true

	for moving_cell_id in moving_cells:
		spawned_rooms[moving_cell_id].global_position = original_positions[moving_cell_id]

	return false


func fix_failed_connections() -> void:
	for cell in room_connections:
		for neighbor_cell in room_connections[cell]:
			if cell >= neighbor_cell:
				continue

			if not positioned_rooms.has(cell) or not positioned_rooms.has(neighbor_cell):
				continue

			if not try_fix_connection(cell, neighbor_cell):
				push_warning(
					"Could not fix connection: "
					+ str(cell) + " -> " + str(neighbor_cell)
				)

func create_minimap() -> void:
	var minimap_scene = preload("res://scenes/minimap.tscn")
	minimap = minimap_scene.instantiate()

	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 10
	get_tree().current_scene.add_child(canvas_layer)
	canvas_layer.add_child(minimap)

	var quest_tracker_scene = preload("res://scenes/quest_tracker.tscn")
	var quest_tracker = quest_tracker_scene.instantiate()
	canvas_layer.add_child(quest_tracker)

	quest_tracker.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	quest_tracker.size = Vector2(320, 130)
	quest_tracker.position.x -= 8
	quest_tracker.position.y = 328

	var minimap_button = Button.new()
	minimap_button.text = "Hide Map"
	canvas_layer.add_child(minimap_button)

	minimap_button.pressed.connect(func():
		minimap.visible = not minimap.visible
		if minimap.visible:
			minimap_button.text = "Hide Map"
		else:
			minimap_button.text = "Show Map"
		quest_tracker.visible = minimap.visible and not QuestManager.active_quests.is_empty()
	)

	var open_doors_button = Button.new()
	open_doors_button.name = "OpenDoorsButton"
	open_doors_button.text = "OPEN DOORS"
	open_doors_button.position = Vector2(8, 40)
	canvas_layer.add_child(open_doors_button)

	open_doors_button.pressed.connect(open_active_room)

	minimap.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	minimap.size = Vector2(320, 320)
	minimap.position.x -= 8
	minimap.set_dungeon_data(spawned_rooms, room_connections, player)

	player.reveal_full_dungeon_map_requested.connect(minimap.reveal_full_dungeon_map)
	minimap.room_discovered.connect(_on_room_discovered)

	for room in spawned_rooms.values():
		room.room_entered.connect(_on_room_entered)

func spawn_player() -> void:
	var start_room = spawned_rooms[start_cell]
	#player = preload("res://scenes/player.tscn").instantiate()
	#get_tree().current_scene.add_child(player)
	print("PLAYER PATH: ", player.get_path())
	var tilemap = start_room.get_node("tilemap")
	var room_center = tilemap.get_used_rect().get_center()
	
	player.global_position = tilemap.to_global(
		tilemap.map_to_local(Vector2i(room_center))
	
	)

func _on_room_discovered(cell: Vector2i) -> void:
	var room=spawned_rooms.get(cell)
	if room:
		room.reveal()

func _on_room_entered(room: Node2D) -> void:
	if room == spawned_rooms.get(start_cell):
		return

	if room.encounter_active or room.encounter_completed:
		return

	active_encounter_room = room

	var enemy_count := randi_range(
		mini(min_enemies, max_enemies),
		maxi(min_enemies, max_enemies)
	)

	room.start_encounter(enemy_scene, enemy_count)

func open_active_room() -> void:
	if active_encounter_room == null:
		return

	active_encounter_room.open_doors()
	active_encounter_room = null


@export var locked_door_count: int = 2
@export_range(1, 10) var min_locked_door_depth: int = 2
var chest_rooms: Array[Vector2i] = []
var spawned_key_counts: Dictionary = {}

func generate_locked_doors() -> void:
	var parent_map: Dictionary = {}
	var depth_map: Dictionary = {}

	var queue: Array[Vector2i] = [start_cell]

	parent_map[start_cell] = start_cell
	depth_map[start_cell] = 0

	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()

		for neighbor in room_connections[current]:
			if depth_map.has(neighbor):
				continue

			parent_map[neighbor] = current
			depth_map[neighbor] = depth_map[current] + 1
			queue.append(neighbor)

	var possible_connections: Array = []

	for child_cell in parent_map:
		if child_cell == start_cell or child_cell == end_cell:
			continue

		if depth_map[child_cell] < min_locked_door_depth:
			continue

		var parent_cell: Vector2i = parent_map[child_cell]

		possible_connections.append([parent_cell, child_cell])

	possible_connections.shuffle()

	var selected_connections: Array = []

	for connection in possible_connections:
		if selected_connections.size() >= locked_door_count:
			break

		var too_close := false

		for selected in selected_connections:
			var min_distance := 999999

			for room_a in connection:
				for room_b in selected:
					var distance := get_room_distance(room_a, room_b)
					min_distance = mini(min_distance, distance)

			if min_distance < 3:
				too_close = true
				break

		if too_close:
			continue

		selected_connections.append(connection)

	for connection in selected_connections:
		var room_a: Vector2i = connection[0]
		var room_b: Vector2i = connection[1]

		var direction_a := get_first_marker(room_a, room_b)
		var direction_b := get_opposite_marker(direction_a)

		spawned_rooms[room_a].lock_door(direction_a)
		spawned_rooms[room_b].lock_door(direction_b)

		print(
			"Locked connection: ",
			room_a, " <-> ", room_b,
			" | Depth: ", depth_map[room_b]
		)

	print("Locked doors placed: ", selected_connections.size(), "/", locked_door_count)

func get_starting_accessible_rooms() -> Array[Vector2i]:
	var accessible_rooms: Array[Vector2i] = []
	var visited: Dictionary = {}
	var queue: Array[Vector2i] = [start_cell]

	visited[start_cell] = true

	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		accessible_rooms.append(current)

		for neighbor in room_connections[current]:
			if visited.has(neighbor):
				continue

			var direction := get_first_marker(current, neighbor)

			if spawned_rooms[current].locked_doors.has(direction):
				continue

			visited[neighbor] = true
			queue.append(neighbor)

	return accessible_rooms

func link_connected_doors() -> void:
	for room_cell in room_connections:
		for neighbor_cell in room_connections[room_cell]:
			if room_cell < neighbor_cell:
				var room_a = spawned_rooms[room_cell]
				var room_b = spawned_rooms[neighbor_cell]

				var direction_a := get_first_marker(room_cell, neighbor_cell)
				var direction_b := get_opposite_marker(direction_a)

				room_a.connected_doors[direction_a] = {
					"room": room_b,
					"direction": direction_b
				}

				room_b.connected_doors[direction_b] = {
					"room": room_a,
					"direction": direction_a
				}


func spawn_keys() -> void:
	spawned_key_counts.clear()
	
	var regions := get_progression_regions()

	var parent_map: Dictionary = {}
	var queue: Array[Vector2i] = [start_cell]

	parent_map[start_cell] = start_cell

	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()

		for neighbor in room_connections[current]:
			if parent_map.has(neighbor):
				continue

			parent_map[neighbor] = current
			queue.append(neighbor)

	var walkable_tiles: Array[Vector2i] = []

	for y in range(6):
		for x in range(6):
			walkable_tiles.append(Vector2i(x, y))

	for y in range(3):
		for x in range(7, 10):
			walkable_tiles.append(Vector2i(x, y))

	for i in range(regions.size()):
		var region: Array = regions[i]

		var outgoing_locks := 0
		var region_chests := 0

		for room_cell in region:
			if room_cell in chest_rooms:
				region_chests += 1

		for room_cell in region:
			for neighbor in room_connections[room_cell]:
				if not parent_map.has(neighbor):
					continue

				if parent_map[neighbor] != room_cell:
					continue

				var direction := get_first_marker(room_cell, neighbor)
				var opposite_direction := get_opposite_marker(direction)

				var current_locked: bool = spawned_rooms[room_cell].locked_doors.has(direction)
				var neighbor_locked: bool = spawned_rooms[neighbor].locked_doors.has(opposite_direction)

				if current_locked or neighbor_locked:
					outgoing_locks += 1

		var keys_required := outgoing_locks + region_chests

		print("Region ", i + 1, " requires ", keys_required, " keys.")

		if keys_required == 0:
			spawned_key_counts[i]=0
			continue

		var room_candidates: Array[Vector2i] = []
		var chest_room_candidates: Array[Vector2i] = []

		for room_cell in region:
			if room_cell in chest_rooms:
				chest_room_candidates.append(room_cell)
			else:
				room_candidates.append(room_cell)

		room_candidates.shuffle()
		chest_room_candidates.shuffle()
		room_candidates.append_array(chest_room_candidates)

		var room_positions: Dictionary = {}

		for room_cell in room_candidates:
			var room = spawned_rooms[room_cell]
			var tilemap: TileMapLayer = room.get_node("tilemap")
			var valid_cells: Array[Vector2i] = []

			var used_rect := tilemap.get_used_rect()
			var min_x := used_rect.position.x + int(used_rect.size.x * 0.35)
			var max_x := used_rect.position.x + int(used_rect.size.x * 0.65)
			var min_y := used_rect.position.y + int(used_rect.size.y * 0.35)
			var max_y := used_rect.position.y + int(used_rect.size.y * 0.65)

			for cell in tilemap.get_used_cells():
				if tilemap.get_cell_atlas_coords(cell) not in walkable_tiles:
					continue

				if cell.x < min_x or cell.x > max_x:
					continue

				if cell.y < min_y or cell.y > max_y:
					continue

				valid_cells.append(cell)

			valid_cells.shuffle()

			if not valid_cells.is_empty():
				room_positions[room_cell] = valid_cells

		var keys_spawned := 0

		while keys_spawned < keys_required:
			var spawned_this_round := false

			for room_cell in room_candidates:
				if keys_spawned >= keys_required:
					break

				if not room_positions.has(room_cell):
					continue

				var valid_cells: Array = room_positions[room_cell]

				if valid_cells.is_empty():
					continue

				var chosen_cell: Vector2i = valid_cells.pop_back()

				var room = spawned_rooms[room_cell]
				var tilemap: TileMapLayer = room.get_node("tilemap")

				var key = key_pickup_scene.instantiate()
				room.add_child(key)
				key.global_position = tilemap.to_global(tilemap.map_to_local(chosen_cell))

				keys_spawned += 1
				spawned_this_round = true

				print("Key spawned in region ", i + 1, ", room: ", room_cell)

			if not spawned_this_round:
				break
			
		spawned_key_counts[i] = keys_spawned

		if keys_spawned < keys_required:
			push_warning(
				"Region " + str(i + 1) + " needed " +
				str(keys_required) + " keys, but only spawned " +
				str(keys_spawned) + "."
			)

		print("Region ", i + 1, ": spawned ", keys_spawned, "/", keys_required, " keys.")

func get_locked_away_rooms() -> Array[Vector2i]:
	var accessible_rooms := get_starting_accessible_rooms()
	var locked_away_rooms: Array[Vector2i] = []

	for room_cell in spawned_rooms:
		if room_cell in accessible_rooms:
			continue

		locked_away_rooms.append(room_cell)

	return locked_away_rooms

func spawn_chests() -> void:
	chest_rooms.clear()
	var eligible_rooms := get_locked_away_rooms()
	eligible_rooms.shuffle()

	var selected_rooms: Array[Vector2i] = []

	var walkable_tiles: Array[Vector2i] = []

	for y in range(6):
		for x in range(6):
			walkable_tiles.append(Vector2i(x, y))

	for y in range(3):
		for x in range(7, 10):
			walkable_tiles.append(Vector2i(x, y))

	for room_cell in eligible_rooms:
		if selected_rooms.size() >= max_chests:
			break

		if randf() > chest_spawn_chance:
			continue

		var too_close := false

		for selected_room in selected_rooms:
			if get_room_distance(room_cell, selected_room) < min_chest_room_distance:
				too_close = true
				break

		if too_close:
			continue

		var room = spawned_rooms[room_cell]
		var tilemap: TileMapLayer = room.get_node("tilemap")
		var valid_cells: Array[Vector2i] = []

		var used_rect := tilemap.get_used_rect()
		var min_x := used_rect.position.x + int(used_rect.size.x * 0.35)
		var max_x := used_rect.position.x + int(used_rect.size.x * 0.65)
		var min_y := used_rect.position.y + int(used_rect.size.y * 0.35)
		var max_y := used_rect.position.y + int(used_rect.size.y * 0.65)

		for cell in tilemap.get_used_cells():
			if tilemap.get_cell_atlas_coords(cell) not in walkable_tiles:
				continue

			if cell.x < min_x or cell.x > max_x:
				continue

			if cell.y < min_y or cell.y > max_y:
				continue

			valid_cells.append(cell)

		if valid_cells.is_empty():
			push_warning("No valid central chest positions in room: " + str(room_cell))
			continue

		var chosen_cell: Vector2i = valid_cells.pick_random()

		var chest = chest_scene.instantiate()
		room.add_child(chest)
		chest.global_position = tilemap.to_global(tilemap.map_to_local(chosen_cell))

		selected_rooms.append(room_cell)
		chest_rooms.append(room_cell)

		print("Chest spawned in room: ", room_cell)

	print("Total chests spawned: ", selected_rooms.size(), "/", max_chests)

func get_room_distance(start: Vector2i, target: Vector2i) -> int:
	if start == target:
		return 0

	var visited: Dictionary = {start: 0}
	var queue: Array[Vector2i] = [start]

	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()

		for neighbor in room_connections[current]:
			if neighbor in visited:
				continue

			var distance: int = visited[current] + 1
			visited[neighbor] = distance

			if neighbor == target:
				return distance

			queue.append(neighbor)

	return 999999

func get_progression_regions() -> Array:
	var regions: Array = []
	var visited: Dictionary = {}

	for room_cell in spawned_rooms:
		if visited.has(room_cell):
			continue

		var region: Array[Vector2i] = []
		var queue: Array[Vector2i] = [room_cell]

		visited[room_cell] = true

		while not queue.is_empty():
			var current: Vector2i = queue.pop_front()
			region.append(current)

			for neighbor in room_connections[current]:
				if visited.has(neighbor):
					continue

				var direction := get_first_marker(current, neighbor)

				if spawned_rooms[current].locked_doors.has(direction):
					continue

				visited[neighbor] = true
				queue.append(neighbor)

		regions.append(region)

	return regions

func debug_progression_regions() -> void:
	var regions := get_progression_regions()

	var parent_map: Dictionary = {}
	var queue: Array[Vector2i] = [start_cell]

	parent_map[start_cell] = start_cell

	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()

		for neighbor in room_connections[current]:
			if parent_map.has(neighbor):
				continue

			parent_map[neighbor] = current
			queue.append(neighbor)

	print("\n========== PROGRESSION REGIONS ==========")

	for i in range(regions.size()):
		var region: Array = regions[i]
		var outgoing_locks := 0
		var region_chests := 0

		for room_cell in region:
			if room_cell in chest_rooms:
				region_chests += 1

			for neighbor in room_connections[room_cell]:
				if parent_map[neighbor] != room_cell:
					continue

				var direction := get_first_marker(room_cell, neighbor)
				var opposite_direction := get_opposite_marker(direction)

				var current_locked: bool = spawned_rooms[room_cell].locked_doors.has(direction)
				var neighbor_locked: bool = spawned_rooms[neighbor].locked_doors.has(opposite_direction)

				if current_locked or neighbor_locked:
					outgoing_locks += 1

		print("Region ", i + 1)
		print("Rooms: ", region)
		print("Outgoing locks: ", outgoing_locks)
		print("Chests: ", region_chests)
		print("Keys required: ", outgoing_locks + region_chests)

	print("=========================================\n")

func validate_progression() -> void:
	print("\n========== PROGRESSION VALIDATION ==========")

	var room_count: int = spawned_rooms.size()
	var edge_count: int = 0

	for room_cell in room_connections:
		for neighbor in room_connections[room_cell]:
			if room_cell < neighbor:
				edge_count += 1

	var parent_map: Dictionary = {}
	var queue: Array[Vector2i] = [start_cell]

	parent_map[start_cell] = start_cell

	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()

		for neighbor in room_connections[current]:
			if parent_map.has(neighbor):
				continue

			parent_map[neighbor] = current
			queue.append(neighbor)

	var all_rooms_reachable: bool = parent_map.size() == room_count
	var is_tree: bool = edge_count == room_count - 1

	print("Rooms: ", room_count)
	print("Connections: ", edge_count)
	print("All rooms reachable: ", all_rooms_reachable)
	print("Dungeon is a tree: ", is_tree)

	if not all_rooms_reachable:
		push_error("PROGRESSION VALIDATION FAILED: Some rooms are unreachable!")

	if not is_tree:
		push_warning("Dungeon is not a tree. Progression validation may need adjustment.")

	var regions := get_progression_regions()
	var all_regions_valid: bool = true

	for i in range(regions.size()):
		var region: Array = regions[i]
		var outgoing_locks: int = 0
		var region_chests: int = 0

		for room_cell in region:

			if room_cell in chest_rooms:
				region_chests += 1

			for neighbor in room_connections[room_cell]:

				if not parent_map.has(neighbor):
					continue

				if parent_map[neighbor] != room_cell:
					continue

				var direction := get_first_marker(room_cell, neighbor)
				var opposite_direction := get_opposite_marker(direction)

				var current_locked: bool = spawned_rooms[room_cell].locked_doors.has(direction)
				var neighbor_locked: bool = spawned_rooms[neighbor].locked_doors.has(opposite_direction)

				if current_locked or neighbor_locked:
					outgoing_locks += 1

		var keys_required: int = outgoing_locks + region_chests
		var keys_spawned: int = int(spawned_key_counts.get(i, 0))

		var region_valid: bool = keys_spawned == keys_required

		print("\nRegion ", i + 1)
		print("Outgoing locks: ", outgoing_locks)
		print("Chests: ", region_chests)
		print("Keys required: ", keys_required)
		print("Keys spawned: ", keys_spawned)
		print("Valid: ", region_valid)

		if not region_valid:
			all_regions_valid = false
			push_error(
				"Region " + str(i + 1) +
				" does not have the correct number of keys!"
			)

	var progression_valid: bool = (
		all_rooms_reachable
		and is_tree
		and all_regions_valid
	)

	print("\nOVERALL PROGRESSION: ", progression_valid)
	print("============================================\n")

func spawn_npcs() -> void:
	if npc_scene == null:
		push_warning("NPC scene has not been assigned!")
		return

	var eligible_rooms: Array[Vector2i] = []

	for room_cell in spawned_rooms:
		if room_cell == start_cell or room_cell == end_cell:
			continue

		if room_cell in chest_rooms:
			continue

		eligible_rooms.append(room_cell)

	eligible_rooms.shuffle()

	var target_count := randi_range(
		mini(min_npcs, max_npcs),
		maxi(min_npcs, max_npcs)
	)

	var available_npc_types: Array[NPC.NPCType] = [
		NPC.NPCType.VILLAGER,
		NPC.NPCType.BUYER
	]
	available_npc_types.shuffle()

	target_count = mini(target_count, available_npc_types.size())

	var walkable_tiles: Array[Vector2i] = []

	for y in range(6):
		for x in range(6):
			walkable_tiles.append(Vector2i(x, y))

	for y in range(3):
		for x in range(7, 10):
			walkable_tiles.append(Vector2i(x, y))

	var spawned_count := 0

	for room_cell in eligible_rooms:
		if spawned_count >= target_count:
			break

		var room = spawned_rooms[room_cell]
		var tilemap: TileMapLayer = room.get_node("tilemap")

		var valid_cells: Array[Vector2i] = []

		var used_rect := tilemap.get_used_rect()
		var min_x := used_rect.position.x + int(used_rect.size.x * 0.35)
		var max_x := used_rect.position.x + int(used_rect.size.x * 0.65)
		var min_y := used_rect.position.y + int(used_rect.size.y * 0.35)
		var max_y := used_rect.position.y + int(used_rect.size.y * 0.65)

		for cell in tilemap.get_used_cells():
			if tilemap.get_cell_atlas_coords(cell) not in walkable_tiles:
				continue

			if cell.x < min_x or cell.x > max_x:
				continue

			if cell.y < min_y or cell.y > max_y:
				continue

			valid_cells.append(cell)

		valid_cells.shuffle()

		var chosen_cell := Vector2i.ZERO
		var position_found := false

		for cell in valid_cells:
			var candidate_position := tilemap.to_global(
				tilemap.map_to_local(cell)
			)

			var occupied := false

			for child in room.get_children():
				if not child is Node2D:
					continue

				var has_interactable := (
					child.find_child("Interactable", true, false) != null
				)

				if child is KeyPickup or child is NPC or has_interactable:
					if child.global_position.distance_to(candidate_position) < TILE_SIZE * 2:
						occupied = true
						break

			if occupied:
				continue

			chosen_cell = cell
			position_found = true
			break

		if not position_found:
			continue

		var npc_instance = npc_scene.instantiate() as NPC

		if npc_instance == null:
			push_warning("NPC scene root must have the NPC script attached!")
			continue

		npc_instance.npc_type = available_npc_types[spawned_count]
		
		if npc_instance.npc_type == NPC.NPCType.BUYER:
			npc_instance.merchant_stock = buyer_merchant_stock
			
		room.add_child(npc_instance)

		npc_instance.global_position = tilemap.to_global(
			tilemap.map_to_local(chosen_cell)
		) + Vector2(0, -16)

		spawned_count += 1

		print(
			"NPC spawned in room: ",
			room_cell,
			" | Type: ",
			NPC.NPCType.keys()[npc_instance.npc_type]
		)

	print("Total NPCs spawned: ", spawned_count, "/", target_count)
