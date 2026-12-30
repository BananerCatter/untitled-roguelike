class_name Bomb extends Area2D

@export var throw_speed: float = 350.0
@export var explosion_radius: float = 96.0
@export var explosion_lifetime: float = 0.15

@onready var fuse_timer: Timer = $FuseTimer

var throw_direction: Vector2 = Vector2.ZERO
var attacker_stats: Stats
var explosion_damage: float = 0.0
var is_thrown: bool = false
var has_exploded: bool = false

func _ready() -> void:
	fuse_timer.wait_time = 2.5
	fuse_timer.one_shot = true
	fuse_timer.timeout.connect(_explode)
	body_entered.connect(_on_body_entered)

func launch(direction: Vector2, player_stats: Stats, weapon_damage: float) -> void:
	throw_direction = direction.normalized()
	attacker_stats = player_stats
	explosion_damage = weapon_damage * 1.5

	is_thrown = true
	rotation = throw_direction.angle()
	fuse_timer.start()

func _physics_process(delta: float) -> void:
	if not is_thrown or has_exploded:
		return

	global_position += throw_direction * throw_speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body == get_tree().get_first_node_in_group("player"):
		return

	if body is CharacterBody2D:
		return

	is_thrown = false

func _explode() -> void:
	if has_exploded:
		return

	has_exploded = true
	is_thrown = false
	fuse_timer.stop()

	var explosion_shape := CircleShape2D.new()
	explosion_shape.radius = explosion_radius

	var explosion_hitbox := Hitbox.new(
		attacker_stats,
		explosion_lifetime,
		explosion_shape,
		0,
		Hitlog.new()
	)

	get_tree().current_scene.add_child(explosion_hitbox)
	explosion_hitbox.global_position = global_position
	explosion_hitbox.total_damage = explosion_damage

	queue_redraw()
	await get_tree().create_timer(explosion_lifetime).timeout
	queue_free()

func _draw() -> void:
	if has_exploded:
		draw_circle(Vector2.ZERO, explosion_radius, Color(1.0, 0.3, 0.05, 0.25))
		draw_arc(Vector2.ZERO, explosion_radius, 0.0, TAU, 64, Color.ORANGE, 3.0)
