## ------------------------------------------------------------------
## Menu — Title screen with start button and high-score display
## ------------------------------------------------------------------
extends Control

@onready var high_score_label: Label = $VBoxContainer/HighScoreLabel


func _ready() -> void:
	high_score_label.text = "🏆 HIGH SCORE: %d" % GameManager.high_score
	AudioManager.play_music("menu")


func _on_start_button_pressed() -> void:
	GameManager.start_game()
