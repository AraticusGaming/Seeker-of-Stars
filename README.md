# Seeker of Stars

A 2D pixel-art action survival RPG built in Godot.

Troy and Allie are trapped aboard a derelict ship after an alien attack, and the ship is being pulled into a star. With roughly two years before impact, they have to restore power, survive what's still aboard, and find a way home.

## Status

Pre-production. Core systems are in and tested. A placeholder test room lets you move Troy and Allie around (press F5 in Godot).

Built with **Godot 4.5**.

## Docs

- [Game Design Document](docs/design/game-design.md)
- [Architecture](docs/architecture.md): how the code is organized and how to add content

## Running the tests

```
godot --headless --path . res://tests/core_test.tscn
godot --headless --path . res://tests/movement_test.tscn
```

## Controls (test room)

| Action | Keyboard | Gamepad |
|---|---|---|
| Move | WASD / arrows | Left stick |
| Sprint | Shift | Left bumper |
| Sneak | Ctrl or C | Right bumper |
| Dodge | Space | B |
| Swap Troy / Allie (test room only) | F2 | — |

In the real game there is no free swap: the story and split objectives decide who you're playing.

## Rating

Mature: contains gore and violence.
