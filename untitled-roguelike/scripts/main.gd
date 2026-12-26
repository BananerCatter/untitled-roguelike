extends Node
@onready var main_lvl_scene= load("uid://cmu2qrnde2at7")
@export var main_menu: MainMenu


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
	SaveManager.load_data()
	main_level=main_lvl_scene.instantiate()
	main_menu.start_in_dungeon = SaveManager.settings_file.spawn_in_dungeon
	print (main_menu.start_in_dungeon)
	
func _on_main_menu_game_start() -> void:
	var dungeon_start: bool = %MainMenu.start_in_dungeon
	%MainMenu.queue_free()
	main_level.start_in_dungeon = dungeon_start
	add_pausable_child(main_level)
	
	can_pause = true

func toggle_pause() -> void:
	get_tree().paused = ! get_tree().paused
	pause_menu.visible = get_tree().paused
	

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause") and can_pause:
		toggle_pause()


func _on_pause_menu_restart_game() -> void:
	SaveManager.save_data()
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func _on_game_over() -> void:
	get_tree().paused = false
	SaveManager.reset_save()
	get_tree().reload_current_scene()
	
	
func _exit_tree() -> void:
	
	SaveManager.save_data()
