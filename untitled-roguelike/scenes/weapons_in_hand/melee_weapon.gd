class_name HeldWeapon extends Node2D

@export var pivot_point: Marker2D
@export var hitbox_shape: Shape2D
@export var animation: AnimationPlayer
@export var sprite: Sprite2D
@export var rotation_speed: int 
@export var damage: int
@export var base_texture: Texture2D
@export var swing_texture: Texture2D
var animation_array: Array[String] =[]
@export var weapon_trail_handler: WeaponTrailHandler
var current_anim_index: int =0
var max_item_index: int 
var item_from: Item
@export var trail_spawn_point: Marker2D
@export var hitbox_template: CollisionShape2D
var owner_stats: Stats
var hitbox_position: Vector2
@export var attack_manager: AttackManager

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hitbox_position = hitbox_template.position
	hitbox_shape = hitbox_template.shape
	
	for anim:String in animation.get_animation_list():
		if anim.begins_with("LightAttack"):
			animation_array.append(anim)
			max_item_index+=1
			


			
	
func on_light_attack():
	attack_manager.attack_type = attack_manager.ATTACK_TYPE.LIGHT_ATTACK
	attack_manager._generate_hitbox(owner_stats, 0.4, 0.1)
	animation.play(animation_array[current_anim_index])
	current_anim_index +=1
	if current_anim_index >= max_item_index:
		current_anim_index =0


func _physics_process(_delta: float) -> void:
		if weapon_trail_handler:
			weapon_trail_handler.update_trail(trail_spawn_point.global_position)
		

		




func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name in animation_array:
		sprite.texture = base_texture

		await (get_tree().create_timer(0.5).timeout)
		if not animation.is_playing():
			current_anim_index=0
	


func _on_animation_player_animation_started(anim_name: StringName) -> void:
	if anim_name in animation_array:
		sprite.texture = swing_texture
