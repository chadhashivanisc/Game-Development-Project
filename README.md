# Kingdom Defense

*Hold the castle until dawn.*

Kingdom Defense is a 2D lane based tower defence game built in Godot 4, developed by a team of students over roughly two months. The design takes its core loop from Plants vs Zombies: a fixed grid, enemies advancing along lanes toward something you must protect, and a build phase between waves where you spend what you earned.

The player defends a castle on a moonlit battlefield. Enemies spawn at the right edge and advance along three lanes toward the castle. The player earns gold by killing them, spends it in a shop that opens after every cleared wave, and places the defences they bought onto a grid of tiles in front of the castle. If three enemies reach the gate, the game is over.

What makes the placement a real decision is that a defence can only attack enemies walking on its own row. A wall of towers in one lane does nothing about the other two. On top of that, enemies carry an armour value that is subtracted from every hit they take, so the cheapest defence becomes almost useless once armoured enemies appear and the player is forced to spend on heavier, slower options. Each of the five defences has a job only it does well: cheap chip damage, heavy anti armour damage, long range, slowing a lane down, or hitting an entire row at once.

The game runs for five waves. Every wave introduces a new enemy type, and every wave multiplies enemy health and damage, so the same enemy is far harder to kill late than it was early. The final wave sends all six types at once, including a wraith that ignores defences entirely and walks straight through them, and ends with an armoured boss.

The game implements enemy movement and spacing, the targeting and combat system, the wave and difficulty systems, the placement grid, the shop and inventory, and the full game loop from the menu through to the win and lose screens. Asset provenance is documented in `assets_license.txt`. The project was built collaboratively in Git, with each member working on their own branch and merging through pull requests.

<img width="1157" height="772" alt="image" src="https://github.com/user-attachments/assets/6df06922-68dd-48d6-bfe7-809e906a2a18" />


## How to play

| | |
|---|---|
| Place a defence | Drag it from the bar at the bottom onto a tile |
| Remove a defence | Click the trash can, then click the defence |
| Buy more | The shop opens after every cleared wave |
| Pause | Esc, or the button in the top right |

A defence only attacks enemies walking on **its own row**, so all three lanes have to be covered. Armoured enemies absorb a flat amount of every hit, which makes cheap defences almost useless against them.

## The defences

| Defence | Cost | Role |
|---|---|---|
| Ember Brazier | 50 | Cheap, fast, short range. Good against unarmoured enemies |
| Rune Mortar | 120 | Slow and heavy. The answer to armour |
| Thorn Ballista | 150 | Long range, covers most of a lane |
| Frost Reliquary | 200 | Low damage, halves enemy speed |
| Soul Shrine | 250 | Damages every enemy on the row at once |

## The enemies

| Enemy | Trait |
|---|---|
| Grave Thrall | The basic enemy |
| Soulflame Hound | Fast and fragile |
| Ossuary Crawler | Quick, lightly armoured |
| Iron Penitent | Heavily armoured tank |
| Wraith Stalker | Ignores defences entirely and walks straight through |
| Ruin Behemoth | The boss, armoured and slow |

Each wave introduces a new type, and every wave multiplies enemy health and damage, so the same enemy is far harder to kill in wave 5 than in wave 1.

## Running it

1. Install [Godot 4.7](https://godotengine.org/download)
2. Clone this repository
3. Open `project.godot` in Godot
4. Press F5

## Built with

- **Godot 4.7**, GDScript
- 2D, OpenGL compatibility renderer
- Shaders and GPU particles for the animated background
- Git with a branch per person, merged through pull requests into `develop`

## Project structure

| File | What it does |
|---|---|
| `main.gd` | Game loop: waves, lives, win and lose |
| `spawner.gd` | Wave composition, spawning, difficulty scaling |
| `enemy.gd` | Enemy movement, spacing, attacking, armour, death |
| `defense.gd` | Targeting, lane restriction, firing |
| `projectile.gd` | Flight, impact, splash and slow effects |
| `grid.gd` | Placement grid and drag and drop |
| `game_state.gd` | Gold, inventory, selection |
| `Scripts/UI/shop.gd` | Between wave shop |
| `pause.gd`, `end_screen.gd` | Pause, win and lose screens |

## Team

| | |
|---|---|
| **Shivani Chadha** | Gameplay programming: enemies, defences, combat, waves, placement grid, difficulty scaling, pause |
| **Jose Pablo González Ávila** | Shop, inventory and drag and drop placement, remove tool |
| **Peng Xier** | Animated background, lighting and particles, music |
| **Jaimin Gadhiya** | Win and lose screens, restart, sound effects |

## Status

A working vertical slice, presented December 2026. The full loop plays start to finish. Known limitations:

- The final wave is harder than intended and needs rebalancing
- No selling or upgrading of placed defences
- Balance has only been tested by the team
