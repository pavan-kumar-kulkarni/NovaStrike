## ------------------------------------------------------------------
## EnemyBullet  — projectile fired by SHOOTER (demon) enemies
## Moves downward, damages player on contact.
## Custom _draw() renders a menacing red/orange fireball.
## ------------------------------------------------------------------
extends Area2D

@export var speed: float = 250.0


func _ready() -> void:
	add_to_group("enemy_bullets")
	if has_node("BodyLabel"):
		$BodyLabel.visible = false


var _time: float = 0.0

func _draw() -> void:
	var flicker := 0.7 + sin(_time * 22.0) * 0.25
	# Outer fire halo
	draw_circle(Vector2.ZERO, 8 * flicker, Color(0.9, 0.15, 0.0, 0.1))
	# Outer fire glow
	draw_circle(Vector2.ZERO, 6 * flicker, Color(0.9, 0.2, 0.05, 0.3))
	# Fire core
	draw_circle(Vector2.ZERO, 4, Color(1.0, 0.4, 0.1, 0.85))
	# Hot center
	draw_circle(Vector2.ZERO, 2, Color(1.0, 0.85, 0.3, 1.0))
	# Bright spark
	draw_circle(Vector2.ZERO, 0.8, Color(1.0, 1.0, 0.9, 1.0))
	# Trail — ember
	draw_line(Vector2.ZERO, Vector2(0, -5), Color(0.95, 0.4, 0.1, 0.5), 2.5)
	draw_line(Vector2(0, -5), Vector2(0, -10), Color(0.7, 0.2, 0.05, 0.2), 1.5)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	position.y += speed * delta

	# Self-destruct when past bottom of screen
	if position.y > get_viewport_rect().size.y + 20.0:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	# Consumed when hitting the player
	if area.is_in_group("player"):
		queue_free()
