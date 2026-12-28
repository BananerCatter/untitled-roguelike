@icon("res://addons/at-icons/node/gears.svg")


class_name StateMachine extends Node
@export var initial_state: State
@export var character: CharacterBody2D
var current_state: State
var current_state_name: String
var state_dict: Dictionary = {}
signal changed_state(state_name: String)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child_state:State in get_children():
		child_state.character = character
		state_dict[child_state.name.to_lower()]= child_state
		child_state.change_state.connect(_on_change_state)
	if initial_state:
		initial_state.enter_state()
		current_state=initial_state
	print (state_dict)


func _on_change_state(new_state_name: String, reset_state: bool = false) ->void:
	if new_state_name == current_state_name.to_lower() and !reset_state:
		return
		
	var new_state: State=state_dict.get(new_state_name.to_lower())
	
	if !new_state:
		return
		
	if current_state:
		current_state.exit_state()

	current_state=new_state
	current_state_name=new_state_name.to_lower()
	
	if current_state:
		current_state.enter_state()
		changed_state.emit(current_state_name)
		
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)
		
		
func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)
