# 🔫 NovaStrike

A **2D vertical shooter** built from scratch in **Godot 4.6.1** using **GDScript**. Demonstrates wave-based gameplay systems, custom `_draw()` rendering with real-time animation, procedural audio generation, and polished game-feel with screen shake, particle explosions, and dynamic BGM layering.

> Built as a portfolio work sample showcasing Godot Engine expertise.

---

## 🎮 Gameplay

Pilot your armored soldier through endless waves of zombies and demons. Shoot to survive — each wave increases spawn rates, enemy speed, and aggression. Collect points, track your wave progress, and chase high scores. The BGM intensifies as waves escalate.

**Controls:** WASD / Arrow keys to move | **Space** to shoot | **ESC** to pause

---

## 🛠 Technical Highlights

### Architecture & Patterns
- **Autoload singletons** — `GameManager` and `AudioManager` provide global state and audio services across all scenes
- **Signal-driven design** — `score_changed`, `lives_changed`, `wave_changed`, `hit` signals decouple gameplay systems
- **Scene composition** — reusable `.tscn` scenes for Player, Enemy, Bullet, Explosion, and ScorePopup
- **Clean separation of concerns** — each script handles one responsibility (movement, spawning, AI, audio, UI)

### Custom Rendering System
- **`_draw()` API** for all game entities — no sprite assets, everything is procedurally drawn
- **Animated soldier player** — engine thrust glow, hexagonal armored body, visor with glow halo, muzzle flash, shoulder pads, boot detail
- **Demon enemies** — pulsing red aura, bat-wing membrane polygons, curved horns, glowing eyes, jagged fangs
- **Zombie enemies** — bent arms with fists, tattered clothing with torn edges, rot patches, blood drip
- **Animated bullets** — player bullets pulse with glow trails, enemy fireballs flicker with ember trails
- **`_time` variable + `queue_redraw()`** — smooth real-time animation at 60fps

### Godot-Specific Features
- **Area2D** collision detection with layer/mask separation (Player=1, Bullets=2, Enemies=4)
- **CPUParticles2D** for one-shot explosion effects
- **CanvasLayer** HUD overlay independent of screen shake
- **Timer** nodes for shoot cooldowns and spawner intervals
- **`@export`** variables for designer-tunable parameters (speed, fire rate, wave duration)
- **`@onready`** node references following Godot best practices
- **Collision layer architecture** — separate layers prevent friendly-fire and enable precise hit detection

### Game Feel & Polish
- **Screen shake** on damage with intensity decay, big shake on death
- **Invulnerability blink** — rapid opacity toggling during i-frames (1.5s duration)
- **Wave banners** — animated "⚔ WAVE N ⚔" text with fade-out
- **Score popups** — floating "+100" text at enemy death position
- **3-layer parallax starfield** — deep/mid/near stars with twinkling, colored palettes (blue/purple/cyan + gold/orange), and glow halos
- **Heart-based HP display** — ❤️/🖤 visual health indicator
- **Pause system** — ESC toggles `get_tree().paused`

### Wave & Spawner System
- **15-second wave duration** with automatic escalation
- **6-parameter compound scaling** — spawn interval, shooter chance, move speed, bullet speed, shoot interval, spawn count all scale per wave
- **Enemy types** — basic (straight movement) and shooter (fires aimed bullets at player)
- **Wave signal** — spawner emits `wave_changed` to trigger banner, SFX, and BGM switches

### Audio System
- **Procedural WAV generation** — all audio files generated via code, zero third-party assets
- **AudioManager singleton** — object pool of 8 `AudioStreamPlayer` nodes for concurrent SFX
- **4 SFX tracks** — shoot, explosion, hit, wave-change
- **4 music tracks** — menu theme, base BGM, tense BGM (waves 3-5), heavy BGM (waves 6+)
- **Dynamic BGM switching** — music intensifies automatically as waves progress

---

## 📁 Project Structure

```
NovaStrike/
├── project.godot              # Engine config (Godot 4.6.1, 480×720, canvas_items stretch)
├── autoload/
│   ├── game_manager.gd        # Singleton — score, lives, wave tracking, scene transitions
│   └── audio_manager.gd       # Singleton — SFX pool, music player, track management
├── scenes/
│   ├── menu.tscn              # Title screen — play button, high score, controls hint
│   ├── game.tscn              # Main gameplay — starfield, spawner, player, HUD
│   ├── game_over.tscn         # Results screen — score, wave reached, best score
│   ├── player.tscn            # Area2D + collision + muzzle point + shoot cooldown
│   ├── enemy.tscn             # Area2D + collision (zombie or demon, drawn via _draw)
│   ├── bullet.tscn            # Area2D + collision (player projectile)
│   ├── enemy_bullet.tscn      # Area2D + collision (enemy fireball)
│   ├── explosion.tscn         # CPUParticles2D one-shot effect
│   └── score_popup.tscn       # Floating "+N" label with animation
├── scripts/
│   ├── menu.gd                # Title screen logic, high score display
│   ├── game.gd                # Main controller — HUD, shake, invuln, banners, popups, pause
│   ├── game_over.gd           # Results display, retry/menu navigation
│   ├── player.gd              # Movement, shooting, animated soldier _draw(), death
│   ├── enemy.gd               # Movement, shooting AI, zombie/demon _draw(), hit flash
│   ├── bullet.gd              # Projectile movement, animated glow _draw()
│   ├── enemy_bullet.gd        # Enemy projectile, animated fireball _draw()
│   ├── spawner.gd             # Wave system, difficulty scaling, enemy factory
│   ├── starfield.gd           # 3-layer parallax with twinkling and colored stars
│   ├── explosion.gd           # Particle cleanup on finish
│   └── score_popup.gd         # Float-up animation with fade
├── audio/
│   ├── shoot.wav              # Gentle pew SFX (procedurally generated)
│   ├── explosion.wav          # Explosion SFX
│   ├── hit.wav                # Damage impact SFX
│   ├── wave.wav               # Wave-change chime SFX
│   ├── bg_music.wav           # Base BGM — Am→Dm→G→C progression (waves 1-2)
│   ├── bg_music_2.wav         # Tense BGM — Dm progression (waves 3-5)
│   ├── bg_music_3.wav         # Heavy BGM — Cm with sub bass (waves 6+)
│   └── menu_music.wav         # Menu theme — Cmaj7 ambient pad
└── .gitignore
```

---

## 🚀 How to Run

1. Install [Godot 4.6+](https://godotengine.org/download)
2. Clone this repository
3. Open the project in Godot (`Project > Import > select project.godot`)
4. Press **F5** to play

---

## 💡 Design Decisions

| Decision | Rationale |
|---|---|
| **`_draw()` over sprites** | Demonstrates procedural rendering skill — no external art dependencies |
| **GDScript over C#** | Tighter engine integration, faster iteration, idiomatic for Godot |
| **Autoload singletons** | Global state (score, lives) and audio services accessible from any scene |
| **Signals over direct calls** | Loose coupling enables independent testing of each system |
| **Wave-based difficulty** | Compound parameter scaling creates emergent difficulty curve |
| **Dynamic BGM layers** | Music reflects gameplay intensity — immersion without manual triggers |
| **Procedural audio** | Self-contained project with zero third-party assets |
| **480×720 portrait viewport** | Mobile-friendly aspect ratio, vertical shooter convention |

---

## 🔧 Built With

- **Godot Engine 4.6.1** — open-source game engine
- **GDScript** — Python-like scripting language native to Godot
- **No external assets** — all visuals (`_draw()` API), audio (procedural WAV), and code are original

---

*Developed as a technical portfolio piece demonstrating Godot 4 proficiency.*
