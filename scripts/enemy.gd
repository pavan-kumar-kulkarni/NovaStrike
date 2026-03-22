## ------------------------------------------------------------------
## Enemy  — base enemy controller
## Moves downward, dies on player-bullet hit, grants score.
## Two modes: DRIFTER (straight down) and SHOOTER (drifts + fires).
## ------------------------------------------------------------------
extends Area2D

signal destroyed(points: int)       # emitted when killed by player bullet

enum Type { DRIFTER, SHOOTER }

@export var enemy_type: Type = Type.DRIFTER
@export var speed: float = 120.0
@export var points: int = 10
@export var health: int = 1

## --- shooter-specific ---
@export var shoot_interval: float = 2.0
@export var enemy_bullet_scene: PackedScene

## --- explosion ---
@export var explosion_scene: PackedScene

## --- internal ---
var _drift_dir: float = 0.0          # horizontal drift for SHOOTER type
var _shoot_timer: float = 0.0

var _screen_width: float
var _visible_draw: bool = true
var _time: float = 0.0


func _ready() -> void:
	_screen_width = get_viewport_rect().size.x
	add_to_group("enemies")

	# Hide the emoji label — we draw custom shapes instead
	($BodyLabel as Label).visible = false

	if enemy_type == Type.SHOOTER:
		_drift_dir = [-1.0, 1.0].pick_random() * randf_range(30.0, 60.0)
		_shoot_timer = randf_range(0.5, shoot_interval)


func _draw() -> void:
	if not _visible_draw:
		return
	if enemy_type == Type.SHOOTER:
		_draw_demon()
	else:
		_draw_zombie()


func _draw_demon() -> void:
	# Aura glow (pulsing)
	var pulse := 0.6 + sin(_time * 6.0) * 0.3
	draw_circle(Vector2.ZERO, 22.0 * pulse, Color(0.8, 0.1, 0.0, 0.08 * pulse))

	# Wings — bat-like membrane
	var lwing := PackedVector2Array([
		Vector2(-12, -2), Vector2(-26, -14), Vector2(-22, -4),
		Vector2(-28, 2), Vector2(-18, 4), Vector2(-14, 8),
	])
	draw_colored_polygon(lwing, Color(0.4, 0.03, 0.03))
	var rwing := PackedVector2Array([
		Vector2(12, -2), Vector2(26, -14), Vector2(22, -4),
		Vector2(28, 2), Vector2(18, 4), Vector2(14, 8),
	])
	draw_colored_polygon(rwing, Color(0.4, 0.03, 0.03))
	draw_polyline(lwing, Color(0.6, 0.08, 0.05), 1.0)
	draw_polyline(rwing, Color(0.6, 0.08, 0.05), 1.0)

	# Body — dark red angular shape
	var body_pts := PackedVector2Array([
		Vector2(0, -18), Vector2(14, -4), Vector2(12, 14),
		Vector2(-12, 14), Vector2(-14, -4),
	])
	draw_colored_polygon(body_pts, Color(0.65, 0.08, 0.08))
	# Body highlights
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, -14), Vector2(6, -4), Vector2(4, 8), Vector2(-4, 8), Vector2(-6, -4)
	]), Color(0.75, 0.12, 0.1))

	# Horns — curved, thicker
	draw_line(Vector2(-7, -15), Vector2(-10, -22), Color(0.95, 0.25, 0.0), 3.0)
	draw_line(Vector2(-10, -22), Vector2(-14, -26), Color(0.8, 0.15, 0.0), 2.0)
	draw_line(Vector2(7, -15), Vector2(10, -22), Color(0.95, 0.25, 0.0), 3.0)
	draw_line(Vector2(10, -22), Vector2(14, -26), Color(0.8, 0.15, 0.0), 2.0)

	# Eyes — menacing glow with halo
	draw_circle(Vector2(-5, -5), 5.0, Color(1.0, 0.6, 0.0, 0.2))
	draw_circle(Vector2(5, -5), 5.0, Color(1.0, 0.6, 0.0, 0.2))
	draw_circle(Vector2(-5, -5), 3.0, Color(1.0, 0.85, 0.0))
	draw_circle(Vector2(5, -5), 3.0, Color(1.0, 0.85, 0.0))
	draw_circle(Vector2(-5, -5), 1.3, Color(0.9, 0.1, 0.0))
	draw_circle(Vector2(5, -5), 1.3, Color(0.9, 0.1, 0.0))

	# Mouth — jagged fangs
	var mouth := PackedVector2Array([
		Vector2(-7, 5), Vector2(-4, 3), Vector2(-2, 7),
		Vector2(0, 4), Vector2(2, 7), Vector2(4, 3), Vector2(7, 5),
	])
	draw_polyline(mouth, Color(1.0, 0.5, 0.0), 2.0)
	# Chin spike
	draw_line(Vector2(0, 14), Vector2(0, 18), Color(0.5, 0.05, 0.05), 2.0)


func _draw_zombie() -> void:
	# Arms reaching forward (drawn behind body)
	# Left arm — bent at elbow
	draw_line(Vector2(-11, 2), Vector2(-18, -4), Color(0.35, 0.48, 0.22), 3.5)
	draw_line(Vector2(-18, -4), Vector2(-22, -10), Color(0.3, 0.42, 0.18), 3.0)
	draw_circle(Vector2(-22, -10), 2.5, Color(0.3, 0.42, 0.18))  # fist
	# Right arm
	draw_line(Vector2(11, 2), Vector2(18, -4), Color(0.35, 0.48, 0.22), 3.5)
	draw_line(Vector2(18, -4), Vector2(22, -10), Color(0.3, 0.42, 0.18), 3.0)
	draw_circle(Vector2(22, -10), 2.5, Color(0.3, 0.42, 0.18))

	# Body — tattered clothing
	var body_pts := PackedVector2Array([
		Vector2(-10, -8), Vector2(10, -8), Vector2(13, 14),
		Vector2(8, 16), Vector2(3, 13), Vector2(-3, 13),
		Vector2(-8, 16), Vector2(-13, 14),
	])
	draw_colored_polygon(body_pts, Color(0.3, 0.28, 0.22))  # brown rags
	# Torn edges
	draw_polyline(PackedVector2Array([
		Vector2(-13, 14), Vector2(-8, 16), Vector2(-3, 13),
		Vector2(3, 13), Vector2(8, 16), Vector2(13, 14)
	]), Color(0.25, 0.22, 0.16), 1.5)

	# Head — round, sickly green
	draw_circle(Vector2(0, -10), 11.0, Color(0.38, 0.52, 0.28))
	# Darker patches (rot)
	draw_circle(Vector2(-5, -13), 3.0, Color(0.28, 0.4, 0.2))
	draw_circle(Vector2(6, -8), 2.5, Color(0.28, 0.4, 0.2))

	# Eyes — asymmetric, dead look
	# Left eye (larger, glazed)
	draw_circle(Vector2(-4, -11), 3.5, Color(0.92, 0.92, 0.82))
	draw_circle(Vector2(-4, -11), 1.5, Color(0.6, 0.1, 0.1))
	# Right eye (smaller, droopy)
	draw_circle(Vector2(4, -10), 2.8, Color(0.88, 0.85, 0.75))
	draw_circle(Vector2(4, -10), 1.2, Color(0.5, 0.1, 0.1))

	# Mouth — open, jagged teeth
	var mouth := PackedVector2Array([
		Vector2(-5, -4), Vector2(-3, -2), Vector2(-1, -4),
		Vector2(1, -2), Vector2(3, -4), Vector2(5, -3),
	])
	draw_polyline(mouth, Color(0.15, 0.05, 0.05), 2.0)
	# Blood drip
	draw_line(Vector2(2, -2), Vector2(2, 0), Color(0.6, 0.08, 0.05), 1.5)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()  # animate demon aura
	# Move downward
	position.y += speed * delta

	# Horizontal drift for shooters
	if enemy_type == Type.SHOOTER:
		position.x += _drift_dir * delta
		# Bounce off screen edges
		if position.x < 20.0 or position.x > _screen_width - 20.0:
			_drift_dir *= -1.0
			position.x = clampf(position.x, 20.0, _screen_width - 20.0)

		# Shooting logic
		_shoot_timer -= delta
		if _shoot_timer <= 0.0:
			_shoot_timer = shoot_interval
			_fire()

	# Self-destruct when past bottom of screen
	if position.y > get_viewport_rect().size.y + 60.0:
		queue_free()


func take_damage(amount: int = 1) -> void:
	health -= amount
	if health <= 0:
		AudioManager.play_sfx("explosion")
		_spawn_explosion()
		_spawn_score_popup()
		destroyed.emit(points)
		queue_free()
	else:
		# Flash white briefly on hit
		modulate = Color(5.0, 5.0, 5.0, 1.0)
		get_tree().create_timer(0.1).timeout.connect(func(): 
			if is_instance_valid(self): modulate = Color.WHITE
		)


func _spawn_explosion() -> void:
	if explosion_scene == null:
		return
	var expl := explosion_scene.instantiate() as Node2D
	expl.global_position = global_position
	get_tree().current_scene.add_child(expl)


func _fire() -> void:
	if enemy_bullet_scene == null:
		return
	var bullet := enemy_bullet_scene.instantiate() as Node2D
	bullet.global_position = global_position + Vector2(0, 20)
	get_tree().current_scene.add_child(bullet)


## --- score popup ---
func _spawn_score_popup() -> void:
	var game := get_tree().current_scene
	if game.has_method("spawn_score_popup"):
		game.spawn_score_popup(global_position, points)


## --- collision with player bullets ---
func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_bullets"):
		take_damage(1)
