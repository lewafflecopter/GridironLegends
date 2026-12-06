# 🏈 Gridiron Legends

**An anime-style fantasy football RPG made in Godot 4.**

One year ago, Josh was the best high-school player in the state. The night of the
championship, someone planted drugs in his locker. The Titans won, but Josh was kicked off
the team, suspended for a year, and forgotten by every college.

Now he's back, starting from the bottom of the Iron League with a small-town team,
a coach who believes in him, a dog named Goku, and a question nobody can answer:
**who set him up?**

---

## ✨ Features

- **Arcade 8-on-8 football**: 3 linemen, QB, RB, 2 WRs and a TE vs. a full defense
- **Play as a Running Back or a Quarterback**, chosen in the opening cutscene
- **Blitz-style playbook**: six drawn play cards before every snap, with defensive looks to read
- **Real drives**: 2 drives a game (one per half), 30 yards for a first down, a live game clock
- **Moves and magic**:
  - Spin and truck
  - Blink Step, Shockwave and Haste on cooldowns
  - A full-screen **Ultimate** cutaway
- **Passing that rewards reading the field**:
  - Tap for a lob, hold for a bullet
  - Receivers show green / yellow / red for open / tight / covered
- **Progression you can feel**: the Iron League is loose, the Legends League is elite,
  and your stats and teammates push back
- **RPG career**:
  - 10 seasons, 4 leagues
  - Levels, stat points and skill trees
  - Loot with rarities and sets
  - Teammate upgrades and recruits
- **Story and bonds**:
  - Cutscenes and a post-game press conference
  - Bond with Rosa, Kira, Coach Stone and Goku to unlock perks and story scenes
- **Hearthfield**: a town hub with a gear shop, a training hall, mini-games and a Hall of Fame
- **Presentation**:
  - Touchdown celebrations with instant replays
  - Night games, rain and snow
  - A living crowd and an original soundtrack

---

## ▶️ How to play

1. Install **[Godot 4.7](https://godotengine.org/download)** (the standard version is fine).
2. Download this repository: **Code → Download ZIP**, then unzip it.
3. Open Godot and click **Import**, then pick `project.godot` in this folder.
4. Press **F5** (or the ▶ Play button).

The first time you open it, Godot takes a minute to import the 3D models.

---

## 🎮 Controls

| Action | Key |
|---|---|
| Move | **W A S D** or arrow keys |
| Show / hide controls | **H** |
| Spin move | **1** while running (or ;) |
| Truck stick | **2** while running (or [) — time it right before contact |
| Ki Blast (RB) | **4** (hold for Spirit Cannon once unlocked: game pauses, aim with WASD, release to fire) |
| Blink Step / Shockwave / Haste | **5 / 6 / 7** |
| Ultimate | **9** (or F / Q) when the gauge is full |
| Taunt | **8** |
| Call a play | **1–6** on the playbook screen (Enter = coach calls it) |
| Number keys | Top row or numpad both work |
| Throw (QB) | **1–4**: the play freezes. Pick BULLET / TOUCH / LOB (Tab, Q/E or mouse wheel), put the landing spot anywhere your arm can reach with the mouse or WASD (ring shows OPEN / TIGHT / COVERED), click or Enter to throw, Esc to cancel |
| Field General (QB) | **G** in the pocket: freezes the play, top-down view. Pick a receiver (1–4 or click), click the field to draw his route or use the arrows for quick routes, Enter to run it. Use it on any pass play. Practice it in **[6] Field General Lab** on the main menu. |
| Ball Control (QB) | **Shift** while your pass is in the air, once per game: fly the ball yourself. Mouse: left/right turns, up/down raises and lowers the ball, hold left-click faster, hold right-click slower. Keys: A/D bank, W faster, S slower, Space climb to one of your receivers. Unlimited in the Field General Lab. |
| Camera | **C** |
| Snap / Continue | **Enter** |
| Settings / Save & Exit | **Esc** (menu, map, between plays) |
| Team / Stats / Build / Skill tree | **M / K / P / T** |
| In town: talk / pet Goku / bonds | **E / F / B** |

---

## 🛠️ Project layout

```
main.gd       All the game code (field, players, UI, story, town, league)
main.tscn     The single scene that runs main.gd
project.godot Godot project settings
models/       3D characters (Josh, the lineman model, fallback figures)
music/        Stadium theme and town music
```

The stadium, field, town, UI and sound effects are all built in code when the game starts.

---

## 🙏 Credits

- **Game design**: Josh
- **Code**: built with the help of Claude (Anthropic)
- **Hero and player models**: made with [Meshy](https://www.meshy.ai/)
- **Fallback human model**: *Animated Human* by [Quaternius](https://quaternius.com), CC0
- **Engine**: [Godot Engine](https://godotengine.org)

## Project layout

| Folder / file | What's in it |
|---|---|
| `main.gd` | The game itself: gameplay, screens, story flow |
| `data/` | Game data only, safe to tweak: `leagues.gd` (leagues, teams, styles), `skills.gd` (stats, skill trees, abilities, gear), `roster.gd` (teammates, recruits), `playbook.gd` (plays, routes, looks, drills), `story.gd` (bonds, interviews, events) |
| `ui/` | Small drawing pieces: slanted panels, play cards, ability slots, sunburst, camera flashes |
| `anim/` | Animation helpers (stiff arm) |
| `models/`, `music/` | 3D models and music |

Keep the names in `data/` files the same: `main.gd` looks them up by name.
