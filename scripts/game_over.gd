## ------------------------------------------------------------------
## GameOver — Results screen with score, high score, restart
## ------------------------------------------------------------------
extends Control


@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var high_score_label: Label = $VBoxContainer/HighScoreLabel
@onready var wave_reached_label: Label = $VBoxContainer/WaveReachedLabel


func _ready() -> void:
	score_label.text = "🎯 SCORE: %d" % GameManager.score
	high_score_label.text = "🏆 BEST: %d" % GameManager.high_score
	wave_reached_label.text = "🌊 WAVE: %d" % GameManager.current_wave
	AudioManager.stop_music()


func _on_retry_button_pressed() -> void:
	GameManager.start_game()


func _on_menu_button_pressed() -> void:
	GameManager.go_to_menu()
