class_name LevelAtmosphere
extends Resource
## What one level changes in its world's atmosphere (LevelDefinition.atmosphere;
## the rules are in WorldAtmosphere). Everything empty = the world's rules.

## A mood for the whole level ("" = by kind of room, as in the world).
@export var base_mood: StringName = &""
## Rooms (grid cells) with another mood than the rules above give them.
@export var cell_moods: Dictionary[Vector2i, StringName] = {}
## Rooms that must not be given away before a player has gone in (besides the
## world's secret_moods).
@export var secret_cells: Array[Vector2i] = []
## This level's own version of a mood's look (e.g. a heavier "danger").
@export var looks: Dictionary[StringName, AtmosphereLook] = {}
## Local areas inside or across rooms; they win over the rooms.
@export var zones: Array[AtmosphereZone] = []
