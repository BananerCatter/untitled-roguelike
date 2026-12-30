class_name Bomb extends Area2D

@export var throw_speed: float = 100.0
@export var flight_duration: float = 0.9
@export var throw_height: float = 18.0
@export var explosion_radius: float = 96.0
@export var explosion_lifetime: float = 0.15
@export var rotation_speed: float = 8.0
@export var landed_rotation_speed: float = 0.8

@onready var fuse_timer: Timer = $FuseTimer
@onready var sprite: Sprite2D = $Sprite2D

var flight_elapsed: float = 0.0

var throw_direction: Vector2 = Vector2.ZERO
var attacker_stats: Stats
var explosion_damage: float = 0.0
var is_thrown: bool = false
var has_landed: bool = false
var has_exploded: bool = false

var fuse_elapsed: float = 0.0
var beep_timer: float = 0.0
var pulse_progress: float = 1.0

var actual_flight_duration: float = 0.9
var actual_flight_distance: float = 90.0

func _ready() -> void:
	fuse_timer.wait_time = 2.5
	fuse_timer.one_shot = true
	fuse_timer.timeout.connect(_explode)
	body_entered.connect(_on_body_entered)

func launch(direction: Vector2, player_stats: Stats, weapon_damage: float, target_distance: float) -> void:
	throw_direction = direction.normalized()
	attacker_stats = player_stats
	explosion_damage = weapon_damage * 1.5

	actual_flight_distance = minf(target_distance, throw_speed * flight_duration)
	actual_flight_duration = actual_flight_distance / throw_speed
	
	is_thrown = actual_flight_distance > 0.0
	flight_elapsed = 0.0
	sprite.rotation = throw_direction.angle()
	fuse_timer.start()
	
	if not is_thrown:
		has_landed = true
		beep_timer = 0.0

func _process(delta: float) -> void:
	if has_exploded:
		return
	
	if is_thrown:
		var previous_progress := flight_elapsed / actual_flight_duration
		
		flight_elapsed = minf(
			flight_elapsed + delta,
			actual_flight_duration
		)
		
		var progress := flight_elapsed / actual_flight_duration
		
		global_position += throw_direction * actual_flight_distance * (progress - previous_progress)
		
		var height := sin(progress * PI) * throw_height
		
		sprite.global_position = global_position + Vector2.UP * height
		sprite.rotation += rotation_speed * delta
		
		if progress >= 1.0:
			is_thrown = false
			has_landed = true
			sprite.global_position = global_position

	elif has_landed:
		sprite.global_position = global_position
		sprite.rotation += landed_rotation_speed * delta
		
		fuse_elapsed = 2.5 - fuse_timer.time_left
		
		beep_timer -= delta

		if beep_timer <= 0.0:
			var progress:= clampf(fuse_elapsed / 2.5, 0.0, 1.0)
			beep_timer = lerpf(0.65, 0.12, progress)
			pulse_progress = 0.0
		
		pulse_progress = minf(pulse_progress + delta / 0.3, 1.0)
		queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if body == get_tree().get_first_node_in_group("player"):
		return

	if body is CharacterBody2D:
		return

	is_thrown = false
	has_landed = true
	sprite.global_position = global_position
	beep_timer = 0.0

func _draw() -> void:
	if not has_landed or has_exploded:
		return
	
	draw_circle(
		Vector2.ZERO,
		explosion_radius,
		Color(1.0, 0.3, 0.05, 0.07)
	)

	draw_arc(
		Vector2.ZERO,
		explosion_radius,
		0.0,
		TAU,
		64,
		Color(1.0, 0.35, 0.05, 0.35),
		2.0
	)

	if pulse_progress < 1.0:
		var pulse_radius := lerpf(8.0, explosion_radius, pulse_progress)
		var pulse_alpha := 1.0 - pulse_progress

		draw_arc(
			Vector2.ZERO,
			pulse_radius,
			0.0,
			TAU,
			64,
			Color(1.0, 0.45, 0.05, pulse_alpha),
			3.0
		)

func _explode() -> void:
	if has_exploded:
		return

	has_exploded = true
	is_thrown = false
	has_landed = false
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
