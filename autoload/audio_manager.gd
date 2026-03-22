## AudioManager  —  centralized sound playback singleton
## Registered as an autoload so every script can call:
##     AudioManager.play_sfx("shoot")
##     AudioManager.play_music("bg")
extends Node

# ── Sound-effect bus (polyphonic — many can overlap) ──────────
const SFX := {
	"shoot":     preload("res://audio/shoot.wav"),
	"explosion": preload("res://audio/explosion.wav"),
	"hit":       preload("res://audio/hit.wav"),
	"wave":      preload("res://audio/wave.wav"),
}

# ── Music bus (only one track at a time) ──────────────────────
const MUSIC := {
	"bg":   preload("res://audio/bg_music.wav"),
	"bg2":  preload("res://audio/bg_music_2.wav"),
	"bg3":  preload("res://audio/bg_music_3.wav"),
	"menu": preload("res://audio/menu_music.wav"),
}

# We keep a small pool of AudioStreamPlayer nodes so overlapping
# SFX don't cut each other off (object-pool pattern).
const SFX_POOL_SIZE := 8

var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_index := 0                       # round-robin pointer

var _music_player: AudioStreamPlayer      # single dedicated player

# Volume knobs (linear, not dB — converted on playback)
var sfx_volume := 0.8
var music_volume := 0.5


func _ready() -> void:
	# Build the SFX pool
	for i in SFX_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = &"Master"
		add_child(p)
		_sfx_pool.append(p)

	# Build the music player (loops by default)
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = &"Master"
	add_child(_music_player)


# ── Public API ────────────────────────────────────────────────

## Play a named sound effect.  Uses round-robin pooling so
## rapid-fire sounds (e.g. shooting) overlap naturally.
func play_sfx(sfx_name: String) -> void:
	if sfx_name not in SFX:
		push_warning("AudioManager: unknown SFX '%s'" % sfx_name)
		return

	var player := _sfx_pool[_sfx_index]
	_sfx_index = (_sfx_index + 1) % SFX_POOL_SIZE

	player.stream = SFX[sfx_name]
	player.volume_db = linear_to_db(sfx_volume)
	player.play()


## Start looping a music track.  Passing the same name while
## it's already playing is a no-op (avoids restarts on scene
## transitions).
func play_music(track_name: String) -> void:
	if track_name not in MUSIC:
		push_warning("AudioManager: unknown track '%s'" % track_name)
		return

	var stream: AudioStream = MUSIC[track_name]

	# Already playing this exact stream? Skip.
	if _music_player.playing and _music_player.stream == stream:
		return

	_music_player.stream = stream
	_music_player.volume_db = linear_to_db(music_volume)
	_music_player.play()


## Immediately stop whatever music is playing.
func stop_music() -> void:
	_music_player.stop()
