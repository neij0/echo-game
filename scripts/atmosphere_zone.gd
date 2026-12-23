class_name AtmosphereZone
extends Resource
## A part of a level with its own AtmosphereLook (open water, rock tunnels, a
## boss arena): a box over the level's room grid. Listed in Atmosphere.zones;
## the shared camera's focus decides which zone is shown.

@export var zone_name: String = ""
## World level it belongs to (0-based, LevelBuilder.global_level_index);
## -1 = every level.
@export var level_index: int = -1
## In rooms: position = the first room's cell, size = how many rooms
## (fractions are fine).
@export var area: Rect2 = Rect2(0.0, 0.0, 1.0, 1.0)
@export var look: AtmosphereLook


## True when a point of the floor (in rooms) is inside, the box grown by
## margin (in rooms, below 0 = shrunk).
func contains(point: Vector2, margin: float) -> bool:
	return area.grow(margin).has_point(point)
