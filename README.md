# Void Siege

A wave-based top-down space shooter built with Godot 4.

## Play Online
🎮 [Play on itch.io](#) ← add your itch.io link here

## Features
- 5 escalating waves of enemies
- 3 enemy types: Basic, Fast, Heavy
- WASD movement with mouse aim and shoot
- Invincibility frames after taking damage
- Explosion particle effects
- High score persistence between sessions
- Wave-scaling difficulty (faster spawns, higher enemy speed per wave)

## Controls
| Key / Input | Action |
|-------------|--------|
| WASD | Move ship |
| Mouse | Aim |
| Left Click | Shoot |
| R | Restart (after game over) |
| M / Escape | Main Menu |

## Built With
- **Engine:** Godot 4.7
- **Language:** GDScript
- **Rendering:** GL Compatibility (Web-ready)

## Project Structure
```
void-siege/
├── scenes/
│   ├── main_menu.tscn
│   └── game.tscn
├── scripts/
│   ├── main_menu.gd
│   ├── game.gd        # Wave manager, spawner, bullet system, HUD
│   ├── player.gd      # Top-down movement + mouse aim
│   └── enemy.gd       # AI with sinusoidal weave movement
├── icon.svg
└── project.godot
```

## Running Locally
1. Download [Godot 4](https://godotengine.org)
2. Open Godot → Import → select `project.godot`
3. Press F5 to play
