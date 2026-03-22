## ------------------------------------------------------------------
## GameManager  (Autoload Singleton)
## Persists across scene changes. Owns score, high-score, lives,
## and scene-transition helper.
## ------------------------------------------------------------------
extends Node

signal score_changed(new_score: int)
signal lives_changed(new_lives: int)

const SAVE_PATH := "user://highscore.save"

var score: int = 0 :
	set(v):
		score = v
		score_changed.emit(score)

var lives: int = 3 :
	set(v):
		lives = v
		lives_changed.emit(lives)

var high_score: int = 0
var current_wave: int = 1
var is_game_active: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_high_score()


## --------------- public API ---------------

func start_game() -> void:
	score = 0
	lives = 3
	current_wave = 1
	is_game_active = true
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func end_game() -> void:
	is_game_active = false
	if score > high_score:
		high_score = score
		_save_high_score()
	get_tree().change_scene_to_file("res://scenes/game_over.tscn")


func go_to_menu() -> void:
	is_game_active = false
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func add_score(points: int) -> void:
	score += points


func lose_life() -> void:
	lives -= 1
	if lives <= 0:
		# Brief delay so the player sees the death explosion
		get_tree().create_timer(0.8).timeout.connect(end_game)


## --------------- persistence ---------------

func _save_high_score() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_var(high_score)


func _load_high_score() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			high_score = file.get_var()
