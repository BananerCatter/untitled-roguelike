extends Node

signal send_charged_attack(buff_amout:float)
@export var animation_tree: AnimationTree
@export var animation_player: AnimationPlayer

@export var weapon: HeldWeapon
var state_machine: AnimationNodeStateMachinePlayback
var light_attacks: float
var current_anim_index: int
var max_anim_index:int 
@export var charge_timer: Timer
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	state_machine = animation_tree.get("parameters/playback")
	print(light_attacks)

	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_light_attack():
	state_machine.travel("LightAttack")
	current_anim_index +=1
	if current_anim_index >= max_anim_index:
		current_anim_index =0
	animation_player.set("parameters/LightAttack/blend_position", current_anim_index)

func _on_charge():
	state_machine.travel("Charge")	
	
func _on_charge_let_go():
	state_machine.travel("HeavyAttack1")
	send_charged_attack.emit((charge_timer.time_left)/charge_timer.wait_time)
	if not charge_timer.is_stopped():
		charge_timer.stop()
	
func _on_attack_over():
	state_machine.travel("RESET")
