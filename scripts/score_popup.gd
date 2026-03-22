## ------------------------------------------------------------------
## ScorePopup  — floating "+N" text that drifts upward and fades out
## Spawned at the enemy's death position to give satisfying feedback.
## ------------------------------------------------------------------
extends Label

const RISE_SPEED := 60.0     # px/s upward
const LIFETIME := 0.7        # seconds

var _age: float = 0.0


func _ready() -> void:
	# Gold color, centered
	add_theme_color_override("font_color", Color(1.0, 0.9, 0.2, 1.0))
	add_theme_font_size_override("font_size", 16)
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	z_index = 100


func setup(points: int) -> void:
	text = "+%d" % points


func _process(delta: float) -> void:
	_age += delta
	position.y -= RISE_SPEED * delta

	# Fade out over lifetime
	var alpha := 1.0 - (_age / LIFETIME)
	modulate.a = maxf(0.0, alpha)

	# Scale up slightly for pop feel
	var s := 1.0 + _age * 0.4
	scale = Vector2(s, s)

	if _age >= LIFETIME:
		queue_free()
