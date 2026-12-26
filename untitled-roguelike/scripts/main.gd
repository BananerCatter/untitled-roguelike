extends Node
@onready var main_lvl_scene= load("uid://cmu2qrnde2at7")
@export var main_menu: Control


var main_level: MainLevel
@export var pause_menu: CanvasLayer

var can_pause: bool = false
# Called when the node enters the scene tree for the first time.



func add_pausable_child(child:Node) ->void:
	child.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(child)

func _ready() -> void:
	pause_menu.hide()
	SignalBus.game_over.connect(_on_game_over)
	main_level=main_lvl_scene.instantiate()


func _on_main_menu_game_start() -> void:
	var dungeon_start: bool = %MainMenu.start_in_dungeon
	%MainMenu.queue_free()
	main_level.start_in_dungeon = dungeon_start
	add_pausable_child(main_level)
	var data:Dictionary = {}
	#var data:Dictionary = SaveManager.load_game()
	# if data != {}:
		# print(data)
		# await get_tree().physics_frame
		# main_level.player.global_position = Vector2(data["player_position"])
		# main_level.start_in_dungeon = bool(data["start_in_dungeon"])
	can_pause = true
func toggle_pause() -> void:
	get_tree().paused = ! get_tree().paused
	pause_menu.visible = get_tree().paused
	

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause") and can_pause:
		toggle_pause()


func _on_pause_menu_restart_game() -> void:
	# Add the save feature here once it uhh, exists
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func _on_game_over() -> void:
	get_tree().paused = false
	# SaveManager.reset_save()
	get_tree().reload_current_scene()
	
	
# func _exit_tree() -> void:
	
	# SaveManager.save_game({ "start_in_dungeon":bool(main_level.start_in_dungeon),"player_position" : Vector2(main_level.player.global_position),})
