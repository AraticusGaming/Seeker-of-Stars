# Architecture

How the code is organized, and where to go to change things.

## The three rules

1. **GameState holds data, systems hold logic.** Everything that gets saved lives in `GameState`. If it's not in there, it doesn't survive a reload.
2. **Systems never call each other's internals; they talk through `EventBus` signals.** (Reading another system's public functions, like `PowerGrid.is_powered("life_support")`, is fine.)
3. **Content is data, not code.** Subsystems, events and story beats are `.tres` files in `data/`. Adding content should almost never mean editing a script.

## Folder layout

```
scripts/
  autoload/     Global systems (always running)
  core/         Shared helpers (Effects, DataLoader)
  data/         Resource classes for content (StoryBeat, GameEventDef, SubsystemDef)
  world/        Scene base scripts (ShipSection)
data/
  subsystems/   One .tres per powered ship system
  events/       One .tres per random event
  story/        Story beats, in subfolders by act (act1/, act2/...)
dialogue/       Dialogue Manager .dialogue files (coming next)
tests/          Headless test scenes
docs/           Design and architecture docs
```

## The autoloads (load order matters)

| Autoload | Job |
|---|---|
| `EventBus` | Every global signal. Look here first to see what the game can react to. |
| `GameState` | All saved data: time, star clock, crew, supplies, power, flags, sections, journal, RNG. |
| `Clock` | Real-time ticking, pausing, and skipping time (tasks, sleep, blackouts). Owns the star clock. |
| `PowerGrid` | Capacity, battery reserve, which subsystems are on, load shedding. |
| `Supplies` | Scrap, components, food, water, medical. All-or-nothing `spend()`. |
| `Crew` | Troy and Allie: vitals, meals, blackouts, death, character switching. |
| `Story` | Fires story beats when their trigger and conditions line up. |
| `EventDirector` | Rolls random overnight events. |
| `SaveManager` | Save/load slots; autosaves each morning. |

## How time flows

- Exploring: 1 real second = 1 game minute (`Clock.minutes_per_real_second`).
- Menus and dialogue: `Clock.pause("menu")` and `Clock.resume("menu")`.
- Tasks: `Clock.advance_hours(4)`. Sleep: `Clock.sleep_until_morning()`.
- Every skip still fires every `hour_passed` and `day_started`, so vitals, power and events stay correct.

## Adding content

**A new random event:** duplicate a file in `data/events/`, change the `id`, conditions, weight and `effects`. Done.

**A new story beat:** create a `StoryBeat` in `data/story/actN/`. Pick a trigger (day started, flag changed, section entered, or manual), set its conditions, effects and optionally a dialogue file.

**Effects** (shared by beats and events) are a dictionary. See the header of `scripts/core/effects.gd` for every key: supplies, star days, power, flags, vitals, blackouts, journal.

## Story pipeline

- **Flags are the story's memory.** Naming: `act.thing`, e.g. `opening.blast_door_closed`, `allie.parents_found`.
- **Story beats decide WHEN.** They watch triggers and conditions.
- **Dialogue files decide WHAT is said.** Written in Dialogue Manager's screenplay-style `.dialogue` format, one file per scene.
- **The journal shows what happened.** Beats and events write to it, and the morning briefing reads it.

## Testing

```
godot --headless --path . res://tests/core_test.tscn
```

Exit code 0 means every check passed. Run it after changing any core system.
