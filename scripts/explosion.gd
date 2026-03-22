## ------------------------------------------------------------------
## Explosion  — one-shot particle burst + self-destruct
## Spawned at an enemy's position when it dies.
## Uses CPUParticles2D for programmatic particle configuration.
## ------------------------------------------------------------------
extends Node2D

@onready var particles: CPUParticles2D = $CPUParticles2D
@onready var cleanup_timer: Timer = $CleanupTimer


func _ready() -> void:
	# Start the one-shot burst
	particles.emitting = true
	cleanup_timer.start()


func _on_cleanup_timer_timeout() -> void:
	queue_free()
