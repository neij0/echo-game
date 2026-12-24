class_name WorldAtmosphere
extends Resource
## The atmosphere of ONE world (WorldConfig.atmosphere, its files in
## worlds/<world>/atmosphere/): its looks by mood, and which mood each kind of
## room has. Every world brings its own; a world without one keeps its own
## baseline (Darkness, Sonar, WorldLook), nothing is inherited.
## Mood of a room, first match wins:
## 1. LevelAtmosphere.cell_moods (this room of this level)
## 2. LevelAtmosphere.base_mood (this whole level)
## 3. room_moods (this kind of room, everywhere in the world)
## 4. base_mood
## Moods are free names (&"calm", &"danger"...), so a world can have as many as
## it needs. A mood whose look is empty shows the world's own baseline.

## Off = the whole world in its baseline look (the fallback).
@export var enabled: bool = true
@export var looks: Dictionary[StringName, AtmosphereLook] = {}
## The mood of every room nothing else is said about.
@export var base_mood: StringName = &""
@export var room_moods: Dictionary[PackedScene, StringName] = {}
## Rooms with one of these moods are secret: their look stays off, and nothing
## changes near them, until a player has really gone in (AtmosphereZone.secret).
@export var secret_moods: Array[StringName] = []


## The mood of a room of a level.
func mood_of(level: LevelDefinition, placement: RoomPlacement) -> StringName:
	var own: LevelAtmosphere = level.atmosphere
	if own and own.cell_moods.has(placement.cell):
		return own.cell_moods[placement.cell]
	if own and own.base_mood != &"":
		return own.base_mood
	return room_moods.get(placement.room, base_mood)


## The look of a mood in a level (null = the world's baseline).
func look_of(level: LevelDefinition, mood: StringName) -> AtmosphereLook:
	if level and level.atmosphere and level.atmosphere.looks.has(mood):
		return level.atmosphere.looks[mood]
	if not looks.has(mood):
		push_warning("WorldAtmosphere: no look for the mood '%s'" % mood)
	return looks.get(mood)


## The zones of a level: its local zones first (they win), then one per room.
func build_zones(level: LevelDefinition) -> Array[AtmosphereZone]:
	var zones: Array[AtmosphereZone] = []
	if not enabled or level == null:
		return zones
	if level.atmosphere:
		zones.append_array(level.atmosphere.zones)
	for placement: RoomPlacement in level.rooms:
		var zone := AtmosphereZone.new()
		var mood: StringName = mood_of(level, placement)
		zone.zone_name = "%s %s" % [mood, placement.cell]
		zone.mood = mood
		zone.area = Rect2(Vector2(placement.cell), Vector2.ONE)
		zone.look = look_of(level, mood)
		zone.secret = mood in secret_moods or (level.atmosphere != null and placement.cell in level.atmosphere.secret_cells)
		zones.append(zone)
	return zones
