## ------------------------------------------------------------------
## Player  — soldier character controller
## Uses Area2D (detection only, no physics pushing).
## Custom _draw() renders a top-down soldier with gun.
## Moves with WASD/arrows, shoots with Space, clamped to screen.
## ------------------------------------------------------------------
extends Area2D

signal hit                        # emitted when an enemy / enemy bullet touches us
signal died                       # emitted once on final death

## --- tunables (exposed in Inspector) ---
@export var speed: float = 400.0
@export var fire_rate: float = 0.18          # seconds between shots
@export var bullet_scene: PackedScene        # assigned in Inspector
@export var explosion_scene: PackedScene     # big death explosion

## --- internal state ---
var _can_shoot: bool = true
var _screen_size: Vector2
var _dead: bool = false
var _visible_draw: bool = true

@onready var muzzle: Marker2D = $Muzzle
@onready var cooldown: Timer = $ShootCooldown
@onready var body_label: Label = $BodyLabel

## --- color palette ---
var _c_body := Color(0.15, 0.45, 0.25)       # military green
var _c_body_light := Color(0.22, 0.58, 0.32) # highlight green
var _c_body_dark := Color(0.08, 0.28, 0.12)  # dark green
var _c_metal := Color(0.45, 0.47, 0.52)      # gun metal
var _c_metal_dark := Color(0.30, 0.32, 0.36) # dark metal
var _c_visor := Color(0.1, 1.0, 0.5)         # glowing visor
var _c_visor_glow := Color(0.1, 1.0, 0.5, 0.25) # visor glow halo
var _c_muzzle := Color(1.0, 0.85, 0.2, 0.8)  # muzzle flash
var _c_boot := Color(0.15, 0.12, 0.08)       # dark brown boots
var _c_belt := Color(0.35, 0.3, 0.2)         # belt/strap
var _c_thrust := Color(0.3, 0.7, 1.0, 0.5)   # engine thrust
var _time: float = 0.0                        # for animation


func _ready() -> void:
	_screen_size = get_viewport_rect().size
	cooldown.wait_time = fire_rate
	cooldown.one_shot = true
	cooldown.timeout.connect(_on_cooldown_timeout)
	# Hide the old emoji — we draw custom visuals now
	body_label.visible = false


func _draw() -> void:
	if not _visible_draw:
		return

	# === Enhanced Soldier (top-down view, pointing up) ===

	# Engine thrust glow (animated)
	var thrust_pulse := 0.6 + sin(_time * 12.0) * 0.3
	draw_circle(Vector2(-5, 20), 4.0 * thrust_pulse, Color(0.3, 0.7, 1.0, 0.15 * thrust_pulse))
	draw_circle(Vector2(5, 20), 4.0 * thrust_pulse, Color(0.3, 0.7, 1.0, 0.15 * thrust_pulse))
	draw_circle(Vector2(-5, 20), 2.5 * thrust_pulse, _c_thrust)
	draw_circle(Vector2(5, 20), 2.5 * thrust_pulse, _c_thrust)

	# Boots (under body)
	draw_rect(Rect2(-9, 14, 7, 5), _c_boot)
	draw_rect(Rect2(2, 14, 7, 5), _c_boot)
	draw_rect(Rect2(-9, 14, 7, 1), _c_metal_dark)  # boot top edge
	draw_rect(Rect2(2, 14, 7, 1), _c_metal_dark)

	# Body core — hexagonal armored shape
	var body := PackedVector2Array([
		Vector2(0, -16),     # head tip
		Vector2(-14, -4),    # left shoulder
		Vector2(-12, 8),     # left waist
		Vector2(-8, 15),     # left hip
		Vector2(8, 15),      # right hip
		Vector2(12, 8),      # right waist
		Vector2(14, -4),     # right shoulder
	])
	draw_colored_polygon(body, _c_body)

	# Armor highlights — lighter panels
	draw_colored_polygon(PackedVector2Array([
		Vector2(-3, -12), Vector2(3, -12), Vector2(4, -2), Vector2(-4, -2)
	]), _c_body_light)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-5, 1), Vector2(5, 1), Vector2(4, 10), Vector2(-4, 10)
	]), _c_body_light)

	# Body outline
	var outline := PackedVector2Array(body)
	outline.append(body[0])
	draw_polyline(outline, _c_body_dark, 1.5)

	# Belt / utility strap
	draw_line(Vector2(-11, 7), Vector2(11, 7), _c_belt, 2.0)
	draw_circle(Vector2(0, 7), 2.0, _c_metal_dark)  # belt buckle

	# Shoulder pads with edge highlight
	draw_circle(Vector2(-13, -3), 4.5, _c_body_dark)
	draw_circle(Vector2(13, -3), 4.5, _c_body_dark)
	draw_circle(Vector2(-13, -3), 3.0, _c_body)
	draw_circle(Vector2(13, -3), 3.0, _c_body)

	# Visor — glowing neon strip with halo
	draw_circle(Vector2(0, -9), 8.0, _c_visor_glow)  # soft glow halo
	draw_rect(Rect2(-8, -11, 16, 4), _c_visor)
	draw_rect(Rect2(-6, -10, 12, 2), Color(0.8, 1.0, 0.9, 0.9))  # visor highlight

	# Gun barrel (right side, extending upward) — dual-tone
	draw_rect(Rect2(9, -28, 4, 24), _c_metal_dark)
	draw_rect(Rect2(10, -28, 2, 24), _c_metal)   # highlight
	draw_rect(Rect2(8, -30, 6, 3), _c_metal)      # muzzle tip

	# Muzzle flash glow (animated)
	var flash := 0.5 + sin(_time * 20.0) * 0.3
	draw_circle(Vector2(11, -30), 4.0 * flash, Color(1.0, 0.9, 0.3, 0.2 * flash))
	draw_circle(Vector2(11, -30), 2.5, _c_muzzle)

	# Left arm with small sidearm
	draw_rect(Rect2(-12, -1, 3, 10), _c_body_dark)
	draw_rect(Rect2(-13, 2, 2, 5), _c_metal_dark)  # sidearm


func _process(delta: float) -> void:
	if _dead:
		return
	_time += delta
	queue_redraw()  # animate thrust + muzzle glow
	_handle_movement(delta)
	_handle_shooting()


## --------------- movement ---------------

func _handle_movement(delta: float) -> void:
	var input_dir := Vector2.ZERO
	input_dir.x = Input.get_axis("move_left", "move_right")
	input_dir.y = Input.get_axis("move_up", "move_down")

	# Normalize so diagonals aren't faster
	if input_dir.length() > 1.0:
		input_dir = input_dir.normalized()

	position += input_dir * speed * delta

	# Clamp to screen boundaries (with 20px padding)
	position.x = clampf(position.x, 20.0, _screen_size.x - 20.0)
	position.y = clampf(position.y, 20.0, _screen_size.y - 20.0)


## --------------- shooting ---------------

func _handle_shooting() -> void:
	if Input.is_action_pressed("shoot") and _can_shoot:
		_shoot()


func _shoot() -> void:
	if bullet_scene == null:
		return
	_can_shoot = false
	cooldown.start()

	var bullet := bullet_scene.instantiate() as Node2D
	bullet.global_position = muzzle.global_position
	# Add bullet to the current scene tree (parent of player's parent)
	get_tree().current_scene.add_child(bullet)
	AudioManager.play_sfx("shoot")


func _on_cooldown_timeout() -> void:
	_can_shoot = true


## --------------- damage ---------------

func die() -> void:
	if _dead:
		return
	_dead = true
	# Spawn big explosion at player position
	if explosion_scene:
		var expl := explosion_scene.instantiate() as Node2D
		expl.global_position = global_position
		get_tree().current_scene.add_child(expl)
	AudioManager.play_sfx("explosion")
	# Hide player soldier
	_visible_draw = false
	queue_redraw()
	set_process(false)
	died.emit()


func _on_area_entered(area: Area2D) -> void:
	# React to enemy bullets or enemies touching us
	if area.is_in_group("enemy_bullets") or area.is_in_group("enemies"):
		hit.emit()
