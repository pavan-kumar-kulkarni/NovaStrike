## ------------------------------------------------------------------
## Spawner  — timer-based enemy factory with wave system
## Creates enemies at random positions along the top edge.
## Waves advance every WAVE_DURATION seconds, scaling all params.
## ------------------------------------------------------------------
extends Node

signal wave_changed(new_wave: int)

@export var enemy_scene: PackedScene

## --- wave configuration ---
const WAVE_DURATION := 15.0              # seconds per wave
const MAX_WAVES := 99

## --- base params (wave 1 values) ---
var _base_spawn_interval: float = 1.5
var _base_shooter_chance: float = 0.15
var _base_enemy_speed_min: float = 100.0
var _base_enemy_speed_max: float = 160.0
var _base_shooter_speed_min: float = 80.0
var _base_shooter_speed_max: float = 120.0
var _base_shoot_interval: float = 2.0

## --- current params (adjusted per wave) ---
var spawn_interval: float = 1.5
var shooter_chance: float = 0.15
var enemy_speed_min: float = 100.0
var enemy_speed_max: float = 160.0
var shooter_speed_min: float = 80.0
var shooter_speed_max: float = 120.0
var shoot_interval: float = 2.0

## --- internal ---
var _spawn_timer: float = 0.0
var _wave_timer: float = 0.0
var _screen_width: float
var current_wave: int = 1


func _ready() -> void:
	_screen_width = get_tree().root.content_scale_size.x
	if _screen_width <= 0:
		_screen_width = 480.0
	_spawn_timer = spawn_interval
	_wave_timer = WAVE_DURATION


func _process(delta: float) -> void:
	if not GameManager.is_game_active:
		return

	# --- wave timer ---
	_wave_timer -= delta
	if _wave_timer <= 0.0:
		_advance_wave()
		_wave_timer = WAVE_DURATION

	# --- spawn timer ---
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_enemy()
		_spawn_timer = spawn_interval


## --------------- wave scaling ---------------

func _advance_wave() -> void:
	if current_wave >= MAX_WAVES:
		return
	current_wave += 1
	var w := float(current_wave - 1)     # 0-based wave offset

	# Spawn interval gets tighter: 1.5 → 1.3 → 1.1 → ... min 0.4
	spawn_interval = maxf(0.4, _base_spawn_interval - w * 0.12)

	# Shooter chance increases: 15% → 20% → 25% → ... cap 50%
	shooter_chance = minf(0.50, _base_shooter_chance + w * 0.05)

	# Enemy speeds increase
	enemy_speed_min = _base_enemy_speed_min + w * 15.0
	enemy_speed_max = _base_enemy_speed_max + w * 20.0
	shooter_speed_min = _base_shooter_speed_min + w * 10.0
	shooter_speed_max = _base_shooter_speed_max + w * 12.0

	# Shooters fire faster: 2.0 → 1.8 → 1.6 → ... min 0.8
	shoot_interval = maxf(0.8, _base_shoot_interval - w * 0.15)

	wave_changed.emit(current_wave)


## --------------- spawning ---------------

func _spawn_enemy() -> void:
	if enemy_scene == null:
		return

	var enemy := enemy_scene.instantiate()
	var margin := 30.0
	enemy.position = Vector2(
		randf_range(margin, _screen_width - margin),
		-40.0          # just above screen top
	)

	# Decide type
	if randf() < shooter_chance:
		enemy.enemy_type = enemy.Type.SHOOTER
		enemy.points = 25
		enemy.speed = randf_range(shooter_speed_min, shooter_speed_max)
		enemy.shoot_interval = shoot_interval
	else:
		enemy.enemy_type = enemy.Type.DRIFTER
		enemy.points = 10
		enemy.speed = randf_range(enemy_speed_min, enemy_speed_max)

	# Connect destroyed signal to GameManager for scoring
	enemy.destroyed.connect(GameManager.add_score)

	get_tree().current_scene.add_child(enemy)
