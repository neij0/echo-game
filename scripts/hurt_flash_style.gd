class_name HurtFlashStyle
extends Resource
## The short flash on the body of a character that has just been hit: which of
## the two it was, at a glance. Sharp and flat (the whole body, at once), never
## a glow that swells or a wave: those are abilities. One .tres per character
## in vfx/ (the Echo cyan-white, the Guardian gold-white).

@export var color: Color = Color(1.0, 1.0, 1.0)
## Brightness of the flash (above 1 blooms; keep it just there).
@export var energy: float = 4.0
## How much of the body's own look it replaces at its peak.
@export_range(0.0, 1.0) var strength: float = 0.9
## Seconds at the peak, then until it is gone.
@export var hold_time: float = 0.05
@export var fade_time: float = 0.12
