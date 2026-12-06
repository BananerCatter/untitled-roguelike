extends Node

signal send_charged_attack(buff_amout:float)
signal anim_over
@export var animation_tree: AnimationTree
@export var animation_player: AnimationPlayer

@export var weapon: HeldWeapon
var state_machine: AnimationNodeStateMachinePlayback
var current_anim_index: int
var max_anim_index:int = 3 


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	state_machine = animation_tree.get("parameters/playback")


	




func _on_light_attack():
	animation_tree.set("parameters/conditions/light_attack", true)
	animation_tree.set("parameters/conditions/reset_attack",false)
	animation_tree.set("parameters/LightAttack/blend_position", float(current_anim_index)/10.0)

	current_anim_index +=1
	if current_anim_index >= max_anim_index:
		current_anim_index =0


func _on_charge():
	animation_tree.set("parameters/conditions/light_attack", false)
	animation_tree.set("parameters/conditions/reset_attack",false)
	animation_tree.set("parameters/conditions/charge",true)


	
func _on_charge_let_go():
	animation_tree.set("parameters/conditions/reset_attack",false)
	animation_tree.set("parameters/conditions/charge",false)
	animation_tree.set("parameters/conditions/is_done_charging", true)

	
func _on_attack_over():
	animation_tree.set("parameters/conditions/is_done_charging", false)
	animation_tree.set("parameters/conditions/light_attack", false)
	animation_tree.set("parameters/conditions/reset_attack",true)
	anim_over.emit()
	await (get_tree().create_timer(0.5).timeout)
	if state_machine.get_current_node().to_lower() == "reset":
		current_anim_index = 0
