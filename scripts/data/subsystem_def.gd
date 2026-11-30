class_name SubsystemDef
extends Resource
## One ship subsystem that can be powered (life support, lights, the grow bay...).

@export var id: String = ""
@export var display_name: String = ""
## Power units drawn continuously while on.
@export var draw: int = 1
## When capacity drops, lower priority shuts off first.
@export var priority: int = 50
@export_multiline var description: String = ""
