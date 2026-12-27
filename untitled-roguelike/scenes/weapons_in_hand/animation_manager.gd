extends Node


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


	




func _on_light_attack() -> void:
	animation_tree.set("parameters/conditions/parry", false)
	animation_tree.set("parameters/conditions/light_attack", true)
	animation_tree.set("parameters/conditions/reset_attack",false)
	animation_tree.set("parameters/LightAttack/blend_position", float(current_anim_index)/10.0)
	animation_tree.set("parameters/conditions/get_parried", false)
	
	current_anim_index +=1
	if current_anim_index >= max_anim_index:
		current_anim_index =0


func _on_charge() -> void:
	animation_tree.set("parameters/conditions/parry", false)
	animation_tree.set("parameters/conditions/light_attack", false)
	animation_tree.set("parameters/conditions/reset_attack",false)
	animation_tree.set("parameters/conditions/charge",true)
	animation_tree.set("parameters/conditions/get_parried", false)

	
func _on_charge_let_go() -> void:
	animation_tree.set("parameters/conditions/parry", false)
	animation_tree.set("parameters/conditions/reset_attack",false)
	animation_tree.set("parameters/conditions/charge",false)
	animation_tree.set("parameters/conditions/is_done_charging", true)
	animation_tree.set("parameters/conditions/get_parried", false)
	
func _on_attack_over() -> void:
	animation_tree.set("parameters/conditions/parry", false)
	animation_tree.set("parameters/conditions/is_done_charging", false)
	animation_tree.set("parameters/conditions/light_attack", false)
	animation_tree.set("parameters/conditions/reset_attack",true)
	animation_tree.set("parameters/conditions/get_parried", false)
	anim_over.emit()
	await (get_tree().create_timer(0.5).timeout)
	if state_machine.get_current_node().to_lower() == "reset":
		current_anim_index = 0

func _on_parry() -> void:
	animation_tree.set("parameters/conditions/parry", true)
	animation_tree.set("parameters/conditions/is_done_charging", false)
	animation_tree.set("parameters/conditions/light_attack", false)
	animation_tree.set("parameters/conditions/reset_attack",false)
	animation_tree.set("parameters/conditions/get_parried", false)


func _on_get_parried() -> void:
	animation_tree.set("parameters/conditions/parry", false)
	animation_tree.set("parameters/conditions/is_done_charging", false)
	animation_tree.set("parameters/conditions/light_attack", false)
	animation_tree.set("parameters/conditions/reset_attack",false)
	animation_tree.set("parameters/conditions/get_parried", true)
	
