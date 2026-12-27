class_name HeldRangedWeapon extends HeldItem
signal animation_over
signal charge_over
signal give_projectile(projectile:Projectile)

@export var pivot_point: Marker2D
@export var hitbox_shape: Shape2D
@export var animation: AnimationPlayer
@export var sprite: AnimatedSprite2D
@export var rotation_speed: int 
@export var damage: int
@export var muzzle: Marker2D
var current_anim_index: int =0
var max_item_index: int 
var item_from: Item
var owner_stats: Stats
var hitbox_position: Vector2
@export var animation_tree: AnimationTree
var state_machine: AnimationNodeStateMachinePlayback
@export var animation_manager: Node
@export var heavy_mult: float
@export var charge_timer: Timer
var heavy_buff: StatBuff
var charge_mult: float = 0


@export var current_projectile_scene: PackedScene

	
func _ready() -> void:
	item_type = ITEM_TYPE.RANGED_WEAPON
	
	
func on_pull():
	charge_mult = 0.0
	charge_timer.start()
	animation_manager._on_charge()
	

func on_release():
	charge_mult = ((charge_timer.wait_time-charge_timer.time_left))/charge_timer.wait_time
	if charge_mult < 0.15:
		charge_mult = 0

	charge_timer.timeout.emit()
	if not charge_timer.is_stopped():
		charge_timer.stop()
	var current_projectile: Projectile = current_projectile_scene.instantiate()
	current_projectile._add_hitbox(_generate_hitbox(owner_stats, 5, 0.1, heavy_mult+charge_mult, current_projectile.projectile_data.base_damage, current_projectile.hitbox_template.shape, current_projectile.hitbox_template.position))
	give_projectile.emit(current_projectile)
	animation_manager._on_charge_let_go()
	print(current_projectile.global_position)

		
		
		
func _generate_hitbox(character_stats: Stats, duration:float, delay:float, damage_buff:float = 1.0, projectile_damage: float = 0.0, shape:Shape2D= null, pos:Vector2=Vector2.ZERO) -> Hitbox:
	print(owner_stats)
	var hitbox:Hitbox = Hitbox.new (character_stats, duration, shape, damage+projectile_damage, Hitlog.new(), pos,[], false)
	hitbox.total_damage*=damage_buff

	return hitbox

func _on_charge_timer_timeout() -> void:
	charge_over.emit()


	
