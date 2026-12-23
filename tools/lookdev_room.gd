class_name LookdevRoom
extends LevelTest
## Phase C look-dev room (run with F6): the level test, started in the world's
## natural look (WorldConfig.look: real sand and rock textures, walls dressed
## with the rock kit, ripples, sparkle, strata, cracks, moss, barnacles, depth
## tint, silt haze) with the creatures frozen and the oxygen drain off, so one
## room can be looked at calmly and tuned. Every look value is a parameter of
## the two materials in worlds/ocean_look.tres or an export of WorldLook.
## Keys: K = classic / natural look, H = silt haze on / off, plus every key
## of the level test (N / P level, R again, L world ambient, B brightness,
## C cut-away, T trails, F creatures...).
## Atmosphere looks (AtmosphereLook, worlds/ocean/atmosphere/): V = the next
## one (the game's own, A Deep Calm, B Cinematic Abyss, C Bioluminescent;
## fades over), Z = the two-zone demo of level 1 on / off (open water in the
## start room, rock tunnels in the room below it), X = vignette + grain on /
## off (only while a look is shown).
## "-- look <folder> [level number] [pictures]" saves before / after pictures
## (with and without a pulse) and measures the frame rate in both looks
## (LookdevShots; "pictures" = no benchmark).
## "-- haze <folder> [level number]" saves silt haze off / on pictures (dark,
## pulse front, afterglow, at game distance; HazeShots).
## "-- atmosphere [rounds]" measures every atmosphere look on the largest
## level, swimming about and with repeated pulses (AtmosphereBench).

const LOOK_FILES: Array[String] = ["", "res://worlds/ocean/atmosphere/deep_calm.tres",
	"res://worlds/ocean/atmosphere/cinematic_abyss.tres", "res://worlds/ocean/atmosphere/bioluminescent.tres"]
const LOOK_NAMES: Array[String] = ["current", "A Deep Calm", "B Cinematic Abyss", "C Bioluminescent"]
const ZONE_FILES: Array[String] = ["res://worlds/ocean/atmosphere/level_1_1_open_water.tres",
	"res://worlds/ocean/atmosphere/level_1_1_rock_tunnels.tres"]

## Start in the natural look (K switches).
@export var start_natural: bool = true
## Freeze the creatures and stop the oxygen drain at the start.
@export var calm_start: bool = true
## Vignette and grain key X tries out.
@export_range(0.0, 1.0) var try_vignette: float = 0.35
@export_range(0.0, 0.3) var try_grain: float = 0.08

var atmosphere: Atmosphere
var look_index: int = 0
var _screen_on: bool = false

var _haze_density: float = 0.0


func _ready() -> void:
	super._ready()
	atmosphere = _add(Atmosphere.new(), "Atmosphere") as Atmosphere
	if world.look:
		_haze_density = world.look.haze_density
	builder.set_natural_look(start_natural)
	if calm_start:
		set_creatures_frozen(true)
		oxygen_drain = false
		for player: Player in [echo, guardian]:
			player.pressure.drain_scale = 0.0
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if arguments.size() >= 2 and arguments[0] == "look":
		var shots := LookdevShots.new()
		shots.test = self
		shots.folder = arguments[1]
		if arguments.size() >= 3 and arguments[2].is_valid_int():
			shots.level_number = int(arguments[2]) - 1
		shots.benchmark = not arguments.has("pictures")
		add_child(shots)
	elif arguments.size() >= 2 and arguments[0] == "haze":
		var haze_shots := HazeShots.new()
		haze_shots.test = self
		haze_shots.folder = arguments[1]
		if arguments.size() >= 3 and arguments[2].is_valid_int():
			haze_shots.level_number = int(arguments[2]) - 1
		add_child(haze_shots)
	elif arguments.size() >= 1 and arguments[0] == "atmosphere":
		var bench := AtmosphereBench.new()
		bench.test = self
		if arguments.size() >= 2 and arguments[1].is_valid_int():
			bench.bench_runs = int(arguments[1])
		add_child(bench)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo:
		if key.physical_keycode == KEY_K:
			builder.set_natural_look(not builder.natural_look)
			return
		if key.physical_keycode == KEY_H:
			set_haze(world.look.haze_density <= 0.0)
			return
		if key.physical_keycode == KEY_V:
			set_look((look_index + 1) % LOOK_FILES.size())
			return
		if key.physical_keycode == KEY_X:
			_screen_on = not _screen_on
			set_look(look_index)
			return
		if key.physical_keycode == KEY_Z:
			set_zones(atmosphere.zones.is_empty())
			return
	super._unhandled_input(event)


## Fades to one of LOOK_FILES (0 = the game's own look). A copy, so trying the
## vignette and grain never touches the look's file.
func set_look(index: int) -> void:
	look_index = index
	if LOOK_FILES[index] == "":
		atmosphere.look = null
		return
	var shown := (load(LOOK_FILES[index]) as AtmosphereLook).duplicate() as AtmosphereLook
	if _screen_on:
		shown.vignette = try_vignette
		shown.grain = try_grain
	atmosphere.look = shown


## The two-zone demo of the world's first level.
func set_zones(on: bool) -> void:
	atmosphere.zones.clear()
	if on:
		for file: String in ZONE_FILES:
			atmosphere.zones.append(load(file) as AtmosphereZone)


## The silt haze of the natural look on / off.
func set_haze(on: bool) -> void:
	if world.look == null:
		return
	world.look.haze_density = _haze_density if on else 0.0
	builder.set_natural_look(builder.natural_look)


func _info_text() -> String:
	return "%s\nK look: %s (%d kit pieces)   H silt haze: %s   V atmosphere: %s   X vignette + grain %s   Z zones (level 1): %s" % [super._info_text(),
		"NATURAL" if builder.natural_look else "classic", builder.get_dressing_piece_count() if builder.natural_look else 0,
		"on" if world.look and world.look.haze_density > 0.0 else "off",
		LOOK_NAMES[look_index], "on" if _screen_on else "off", _zone_text()]


func _zone_text() -> String:
	if atmosphere == null or atmosphere.zones.is_empty():
		return "off"
	return atmosphere.get_zone().zone_name if atmosphere.get_zone() else "between zones"
