## ------------------------------------------------------------------
## Game — Main gameplay scene controller
## Wires up player signals, manages HUD, handles damage flow.
## Features: screen-shake, invulnerability blink, wave banners,
##           score popups, player death explosion, pause.
## ------------------------------------------------------------------
extends Node2D

@onready var player: Area2D = $Player
@onready var score_label: Label = $HUD/TopBar/ScoreLabel
@onready var lives_label: Label = $HUD/TopBar/LivesLabel
@onready var wave_label: Label = $HUD/TopBar/WaveLabel

## --- invulnerability ---
var _invulnerable: bool = false
var _invuln_timer: float = 0.0
const INVULN_DURATION := 1.5
var _blink_timer: float = 0.0

## --- screen shake ---
var _shake_amount: float = 0.0
const SHAKE_DECAY := 8.0               # how fast shake fades out

## --- wave banner ---
var _banner_label: Label = null
var _banner_timer: float = 0.0

@onready var spawner: Node = $Spawner

const ScorePopupScene := preload("res://scenes/score_popup.tscn")


func _ready() -> void:
	GameManager.is_game_active = true

	# Connect signals
	player.hit.connect(_on_player_hit)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.lives_changed.connect(_on_lives_changed)
	spawner.wave_changed.connect(_on_wave_changed)

	# Initialize HUD
	_update_score_display(GameManager.score)
	_update_lives_display(GameManager.lives)
	_update_wave_display(1)

	# Start background music
	AudioManager.play_music("bg")

	# Create wave banner label (hidden initially)
	_create_wave_banner()


func _process(delta: float) -> void:
	# --- invulnerability blink ---
	if _invulnerable:
		_invuln_timer -= delta
		_blink_timer -= delta

		if _blink_timer <= 0.0:
			_blink_timer = 0.08
			player.modulate.a = 0.2 if player.modulate.a > 0.5 else 1.0

		if _invuln_timer <= 0.0:
			_invulnerable = false
			player.modulate.a = 1.0

	# --- screen shake (offset the scene root) ---
	if _shake_amount > 0.0:
		position = Vector2(
			randf_range(-_shake_amount, _shake_amount),
			randf_range(-_shake_amount, _shake_amount)
		)
		_shake_amount = maxf(0.0, _shake_amount - SHAKE_DECAY * delta)
	else:
		position = Vector2.ZERO

	# --- wave banner fade-out ---
	if _banner_timer > 0.0:
		_banner_timer -= delta
		if _banner_timer <= 0.5:
			_banner_label.modulate.a = maxf(0.0, _banner_timer / 0.5)
		if _banner_timer <= 0.0:
			_banner_label.visible = false

	# --- pause toggle ---
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().paused = not get_tree().paused


## --------------- screen shake ---------------

func _start_shake(intensity: float) -> void:
	_shake_amount = intensity


## --------------- signal handlers ---------------

func _on_player_hit() -> void:
	if _invulnerable:
		return
	_invulnerable = true
	_invuln_timer = INVULN_DURATION
	_blink_timer = 0.0
	AudioManager.play_sfx("hit")
	_start_shake(6.0)
	GameManager.lose_life()

	# If that was the last life, trigger death explosion
	if GameManager.lives <= 0:
		player.die()
		_start_shake(12.0)    # big shake on death


func _on_score_changed(new_score: int) -> void:
	_update_score_display(new_score)


func _on_lives_changed(new_lives: int) -> void:
	_update_lives_display(new_lives)


func _on_wave_changed(new_wave: int) -> void:
	AudioManager.play_sfx("wave")
	_update_wave_display(new_wave)
	_show_wave_banner(new_wave)

	# Switch BGM based on wave intensity
	if new_wave >= 6:
		AudioManager.play_music("bg3")
	elif new_wave >= 3:
		AudioManager.play_music("bg2")


## --------------- wave banner ---------------

func _create_wave_banner() -> void:
	_banner_label = Label.new()
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_banner_label.add_theme_font_size_override("font_size", 32)
	_banner_label.add_theme_color_override("font_color", Color(0.5, 1.0, 0.9, 1.0))
	_banner_label.set_anchors_preset(Control.PRESET_CENTER)
	_banner_label.offset_left = -200
	_banner_label.offset_right = 200
	_banner_label.offset_top = -20
	_banner_label.offset_bottom = 20
	_banner_label.visible = false
	$HUD.add_child(_banner_label)


func _show_wave_banner(wave_num: int) -> void:
	_banner_label.text = "⚔ WAVE %d ⚔" % wave_num
	_banner_label.modulate.a = 1.0
	_banner_label.visible = true
	_banner_timer = 2.0


## --------------- score popup spawning ---------------

func spawn_score_popup(pos: Vector2, points: int) -> void:
	var popup := ScorePopupScene.instantiate()
	popup.global_position = pos
	add_child(popup)
	popup.setup(points)


## --------------- HUD helpers ---------------

func _update_score_display(s: int) -> void:
	score_label.text = "🎯 %d" % s


func _update_lives_display(l: int) -> void:
	var hearts := ""
	for i in range(3):
		hearts += "❤️" if i < l else "🖤"
	lives_label.text = hearts


func _update_wave_display(w: int) -> void:
	wave_label.text = "🌊 WAVE %d" % w
	GameManager.current_wave = w
