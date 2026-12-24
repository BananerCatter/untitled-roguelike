extends Node

signal anim_over
@export var animation_tree: AnimationTree
@export var animation_player: AnimationPlayer

@export var weapon: HeldRangedWeapon
var state_machine: AnimationNodeStateMachinePlayback

func _ready() -> void:
		state_machine = animation_tree.get("parameters/playback")

func _on_charge():
	animation_tree.set("parameters/conditions/reset", false)
	animation_tree.set("parameters/conditions/release",false)
	animation_tree.set("parameters/conditions/pull",true)


	
func _on_charge_let_go():
	animation_tree.set("parameters/conditions/reset",false)
	animation_tree.set("parameters/conditions/pull",false)
	animation_tree.set("parameters/conditions/release", true)

	
func _on_attack_over():
	animation_tree.set("parameters/conditions/pull", false)
	animation_tree.set("parameters/conditions/release", false)
	animation_tree.set("parameters/conditions/reset",true)
	anim_over.emit()
