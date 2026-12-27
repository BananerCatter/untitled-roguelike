extends CharacterBody2D
signal enemy_died(enemy_id: StringName)

@export var stats: Stats
@export var enemy_id : StringName = &"skeleton"

@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("player")
@export var sprite: AnimatedSprite2D
@export var max_speed: float
@export var speed: float
@export var acceleration: float
@export var dash_mult: float 

@export var held_item_scene:PackedScene
var held_item:HeldItem
@export var item:Item

@export var hitbox_shape: Shape2D
var hitbox: Hitbox

@export var dash_duration: Timer 
@export var dash_cooldown: Timer
@export var dash_brake: Timer
var can_dash:bool = true

@export var stamina: float 
@export var max_stamina: float 
@export var stamina_cooldown: Timer
@export var stamina_recovery: float

@export var enter_area: Area2D
@export var exit_area: Area2D
enum CHASE_TYPE{
	FOLLOW,
	PREDICT,
	AVOID,
}
@onready var damage_bar: ProgressBar = %EnemyInfo/VBoxContainer/ProgressBar
@export var chase_type: CHASE_TYPE = CHASE_TYPE.FOLLOW
@export var status_handler: StatusHandler



var direction: Vector2
var dash_direction: Vector2
var player_found: bool =false
var stop: bool = false
var can_attack: bool = false
var can_heavy: bool = true
const COIN_DROP_SCENE = preload("uid://bydp2ju16k206")
@export var min_money_drops:int 
@export var max_money_drops:int
var current_movement_state: String
var current_attack_state: String
var player_seen: bool

func _ready() -> void:
	#stats._init()
	stats.health_changed.connect(_on_health_changed)
	stats.on_death.connect(on_death)
	_on_health_changed(stats.health, stats.current_max_health)
	#add to state machine when done
	exit_area.player=player
	if item:
		held_item = item.held_weapon.instantiate()
		held_item.item_from = item
	else:
		held_item = held_item_scene.instantiate()
		
	add_child(held_item)
	if held_item.item_type == HeldItem.ITEM_TYPE.RANGED_WEAPON:
		if !held_item.give_projectile.is_connected(_shoot_projectile):
			held_item.give_projectile.connect(_shoot_projectile)
	
	print("Enemy: ", name)
	print("Stats ID: ", stats.get_instance_id())
	print("Faction: ", stats.faction)
	print("Hurtbox layer: ", $Hurtbox.collision_layer)
	print("Hurtbox monitorable: ", $Hurtbox.monitorable)

func spawn_money() -> void:
	var coin_count := randi_range(min_money_drops, max_money_drops)

	for i in range(coin_count):
		var coin = COIN_DROP_SCENE.instantiate()
		get_tree().current_scene.add_child.call_deferred(coin)
		coin.global_position = global_position

		var spread_per_drop := randf_range(12.0, 20.0)
		var spread := spread_per_drop * sqrt(float(min_money_drops))
		var angle := randf_range(0.0,TAU)
		var direction := Vector2.RIGHT.rotated(angle)
		var offset := direction * randf_range(spread * 0.4, spread)

		coin.play_animation(offset)
		coin.global_position.y += offset.y

func _shoot_projectile(projectile: Projectile) -> void:
	projectile.direction = held_item.transform.get_scale()
	owner.add_child(projectile)
	projectile.global_transform = held_item.muzzle.global_transform

func _physics_process(_delta: float) -> void:
		velocity = speed * direction
		move_and_slide()

#--------------------------------------------------------------

func _on_exit_area_body_exited(body: Node2D) -> void:
	if body==player:
		player_found=false


func _on_enter_area_body_entered(body: Node2D) -> void:
	if body==player:
		player_found=true


func _on_enter_area_body_exited(body: Node2D) -> void:
	if body==player:
		can_dash=true


func _on_stop_area_body_entered(body: Node2D) -> void:
	if body == player:
		stop=true


func _on_stop_area_body_exited(body: Node2D) -> void:
	if body == player:
		stop=false
		player_found=true


func _on_attack_range_body_entered(body: Node2D) -> void:
	if body == player:
		can_attack = true

func _on_attack_range_body_exited(body: Node2D) -> void:
	if body == player:
		can_attack = false
		
func on_death() ->void:
	enemy_died.emit(enemy_id)
	QuestManager.record_enemy_defeated(enemy_id)
	spawn_money()
	queue_free()
	
	
func _on_movement_state_machine_changed_state(state_name: String) -> void:
	current_movement_state = state_name


func _on_attack_state_machine_changed_state(state_name: String) -> void:
	current_attack_state = state_name


func _on_exit_area_player_detected(_can_see:bool) -> void:
	if player_found:
		player_seen = _can_see
		if held_item.item_type == HeldItem.ITEM_TYPE.RANGED_WEAPON:
			can_attack = _can_see
	else:
		can_attack = false

func _on_health_changed(current_health: int, max_health: int) -> void:
	damage_bar.max_value = max_health
	damage_bar.value = current_health

func force_death() -> void:
	if stats.health > 0:
		stats.take_damage(stats.health)
