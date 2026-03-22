## ------------------------------------------------------------------
## Starfield  — 3-layer parallax starfield with twinkling & colors
## ------------------------------------------------------------------
extends Node2D

## --- layer configuration ---
@export var deep_count: int = 50
@export var deep_speed: float = 15.0
@export var mid_count: int = 35
@export var mid_speed: float = 45.0
@export var near_count: int = 20
@export var near_speed: float = 90.0

## --- internal data ---
var _deep_stars: Array[Vector2] = []
var _deep_sizes: Array[float] = []
var _deep_colors: Array[Color] = []
var _deep_phase: Array[float] = []

var _mid_stars: Array[Vector2] = []
var _mid_sizes: Array[float] = []
var _mid_colors: Array[Color] = []
var _mid_phase: Array[float] = []

var _near_stars: Array[Vector2] = []
var _near_sizes: Array[float] = []
var _near_colors: Array[Color] = []
var _near_phase: Array[float] = []

var _screen_size: Vector2
var _time: float = 0.0

## --- color palettes ---
var _cool_colors: Array[Color] = [
	Color(0.5, 0.6, 1.0),   # blue
	Color(0.6, 0.5, 1.0),   # purple
	Color(0.4, 0.8, 1.0),   # cyan
	Color(0.8, 0.8, 1.0),   # white-blue
]

var _warm_colors: Array[Color] = [
	Color(1.0, 0.95, 0.8),  # warm white
	Color(1.0, 0.8, 0.5),   # gold
	Color(1.0, 0.6, 0.4),   # orange
	Color(0.9, 0.9, 1.0),   # cool white
]


func _ready() -> void:
	_screen_size = get_viewport_rect().size
	_generate_layer(_deep_stars, _deep_sizes, _deep_colors, _deep_phase, deep_count, 0.4, 1.0, _cool_colors, 0.25)
	_generate_layer(_mid_stars, _mid_sizes, _mid_colors, _mid_phase, mid_count, 0.8, 2.0, _cool_colors, 0.50)
	_generate_layer(_near_stars, _near_sizes, _near_colors, _near_phase, near_count, 1.5, 3.5, _warm_colors, 0.80)


func _process(delta: float) -> void:
	_time += delta
	_scroll_layer(_deep_stars, deep_speed, delta)
	_scroll_layer(_mid_stars, mid_speed, delta)
	_scroll_layer(_near_stars, near_speed, delta)
	queue_redraw()


func _draw() -> void:
	# Deep layer — tiny, dim, twinkling
	for i in range(_deep_stars.size()):
		var twinkle := 0.6 + 0.4 * sin(_time * 1.5 + _deep_phase[i])
		var c := _deep_colors[i]
		c.a *= twinkle
		draw_circle(_deep_stars[i], _deep_sizes[i], c)

	# Mid layer — medium, subtle twinkle
	for i in range(_mid_stars.size()):
		var twinkle := 0.7 + 0.3 * sin(_time * 2.0 + _mid_phase[i])
		var c := _mid_colors[i]
		c.a *= twinkle
		draw_circle(_mid_stars[i], _mid_sizes[i], c)

	# Near layer — large, bright, glow halo + twinkle
	for i in range(_near_stars.size()):
		var twinkle := 0.75 + 0.25 * sin(_time * 2.5 + _near_phase[i])
		var c := _near_colors[i]
		c.a *= twinkle
		# Glow halo
		var glow := c
		glow.a = c.a * 0.15
		draw_circle(_near_stars[i], _near_sizes[i] * 2.5, glow)
		# Core
		draw_circle(_near_stars[i], _near_sizes[i], c)


## --------------- helpers ---------------

func _generate_layer(stars: Array[Vector2], sizes: Array[float], colors: Array[Color], phases: Array[float], count: int, min_sz: float, max_sz: float, palette: Array[Color], base_alpha: float) -> void:
	for i in range(count):
		stars.append(Vector2(randf() * _screen_size.x, randf() * _screen_size.y))
		sizes.append(randf_range(min_sz, max_sz))
		var c := palette[randi() % palette.size()]
		c.a = base_alpha
		colors.append(c)
		phases.append(randf() * TAU)


func _scroll_layer(stars: Array[Vector2], spd: float, delta: float) -> void:
	for i in range(stars.size()):
		stars[i].y += spd * delta
		if stars[i].y > _screen_size.y + 5.0:
			stars[i].y = -5.0
			stars[i].x = randf() * _screen_size.x
