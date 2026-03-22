## ------------------------------------------------------------------
## Bullet  — player projectile
## Travels upward, destroys itself off-screen or on enemy hit.
## Custom _draw() renders a glowing energy bolt.
## ------------------------------------------------------------------
extends Area2D

@export var speed: float = 600.0


func _ready() -> void:
	if has_node("BodyLabel"):
		$BodyLabel.visible = false


var _time: float = 0.0

func _draw() -> void:
	var pulse := 0.8 + sin(_time * 18.0) * 0.2
	# Outer glow halo
	draw_circle(Vector2.ZERO, 7 * pulse, Color(0.1, 0.8, 0.3, 0.12))
	# Middle glow
	draw_circle(Vector2.ZERO, 5 * pulse, Color(0.2, 0.9, 0.4, 0.35))
	# Core
	draw_circle(Vector2.ZERO, 3, Color(0.4, 1.0, 0.5, 0.95))
	# Hot center
	draw_circle(Vector2.ZERO, 1.5, Color(0.9, 1.0, 0.95, 1.0))
	# Trail — multi-segment
	draw_line(Vector2.ZERO, Vector2(0, 6), Color(0.3, 0.9, 0.5, 0.5), 2.5)
	draw_line(Vector2(0, 6), Vector2(0, 12), Color(0.2, 0.7, 0.4, 0.2), 1.5)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	position.y -= speed * delta

	# Self-destruct when past top of screen
	if position.y < -20.0:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemies"):
		queue_free()          # bullet is consumed on hit
