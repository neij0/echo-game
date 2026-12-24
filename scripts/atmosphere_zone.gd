class_name AtmosphereZone
extends Resource
## A part of a level with its own AtmosphereLook: a box over the level's room
## grid. The Atmosphere node makes one per room from the world's and the
## level's data (WorldAtmosphere.build_zones); a level can add local ones
## (LevelAtmosphere.zones). The shared camera's focus decides which is shown.

@export var zone_name: String = ""
@export var mood: StringName = &""
## In rooms: position = the first room's cell, size = how many rooms
## (fractions are fine).
@export var area: Rect2 = Rect2(0.0, 0.0, 1.0, 1.0)
## null = the world's own baseline.
@export var look: AtmosphereLook
## Never shown before a player has gone in (Atmosphere.discovery_depth): until
## then the look around it simply stays, so nothing gives the place away.
@export var secret: bool = false


## True when a point of the floor (in rooms) is inside, the box grown by
## margin (in rooms, below 0 = shrunk).
func contains(point: Vector2, margin: float) -> bool:
	return area.grow(margin).has_point(point)
