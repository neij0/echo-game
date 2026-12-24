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
## Atmosphere: Z = the level as in the game, every room in its own look (the
## start) / one look everywhere; V = the next of those (the baseline, A Deep
## Calm, B Cinematic Abyss, C Bioluminescent; fades over), X = vignette +
## grain on / off (only while one look is shown everywhere).
## "-- look <folder> [level number] [pictures]" saves before / after pictures
## (with and without a pulse) and measures the frame rate in both looks
## (LookdevShots; "pictures" = no benchmark).
## "-- haze <folder> [level number]" saves silt haze off / on pictures (dark,
## pulse front, afterglow, at game distance; HazeShots).
## "-- atmosphere [rounds]" measures the atmosphere (baseline, by room, always
## changing) on the largest level, swimming about and with repeated pulses
## (AtmosphereBench).

const LOOK_FILES: Array[String] = ["", "res://worlds/ocean/atmosphere/deep_calm.tres",
	"res://worlds/ocean/atmosphere/cinematic_abyss.tres", "res://worlds/ocean/atmosphere/bioluminescent.tres"]
const LOOK_NAMES: Array[String] = ["baseline", "A Deep Calm", "B Cinematic Abyss", "C Bioluminescent"]

## Start in the natural look (K switches).
@export var start_natural: bool = true
## Freeze the creatures and stop the oxygen drain at the start.
@export var calm_start: bool = true
## Vignette and grain key X tries out.
@export_range(0.0, 1.0) var try_vignette: float = 0.35
@export_range(0.0, 0.3) var try_grain: float = 0.08

var look_index: int = 0
var _screen_on: bool = false

var _haze_density: float = 0.0


func _ready() -> void:
	super._ready()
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


## The Echo's skin: the look before the soft skin, then its options (the game
## wears BALANCED + FINE FUZZ).
const SKIN_FILES: Array[String] = ["", "res://vfx/echo_skin_subtle.tres", "res://vfx/echo_skin_balanced.tres",
	"res://vfx/echo_skin_rich.tres", "res://vfx/echo_skin_balanced_rim.tres", "res://vfx/echo_skin_balanced_fuzz.tres",
	"res://vfx/echo_skin_balanced_fuzz_plus.tres"]
var skin_index: int = 5


## Shows one of SKIN_FILES on the Echo (0 = the plain body).
func set_skin(index: int) -> void:
	skin_index = index
	var style: CharacterSkinStyle = load(SKIN_FILES[index]) as CharacterSkinStyle if SKIN_FILES[index] != "" else null
	for node: Node in find_children("*", "CharacterModel", true, false):
		(node as CharacterModel).set_skin_style(style)


func _skin_name() -> String:
	return ["plain", "SUBTLE", "BALANCED", "RICH", "BALANCED + RIM FIX", "BALANCED + FINE FUZZ", "BALANCED + FUZZ, STRONGER PLACES"][skin_index]


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo:
		if key.physical_keycode == KEY_K:
			builder.set_natural_look(not builder.natural_look)
			return
		if key.physical_keycode == KEY_G:
			set_skin((skin_index + 1) % SKIN_FILES.size())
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
			if atmosphere.follow_world:
				set_look(look_index)
			else:
				atmosphere.follow_world = true
			return
	super._unhandled_input(event)


## Fades to one of LOOK_FILES everywhere (0 = the baseline). A copy, so trying the
## vignette and grain never touches the look's file.
func set_look(index: int) -> void:
	look_index = index
	if LOOK_FILES[index] == "":
		atmosphere.show_only(null)
		return
	var shown := (load(LOOK_FILES[index]) as AtmosphereLook).duplicate() as AtmosphereLook
	if _screen_on:
		shown.vignette = try_vignette
		shown.grain = try_grain
	atmosphere.show_only(shown)


## The silt haze of the natural look on / off.
func set_haze(on: bool) -> void:
	if world.look == null:
		return
	world.look.haze_density = _haze_density if on else 0.0
	builder.set_natural_look(builder.natural_look)


func _info_text() -> String:
	return "%s\nK look: %s (%d kit pieces)   H silt haze: %s   Z / V atmosphere: %s   X vignette + grain %s   G Echo skin: %s" % [super._info_text(),
		"NATURAL" if builder.natural_look else "classic", builder.get_dressing_piece_count() if builder.natural_look else 0,
		"on" if world.look and world.look.haze_density > 0.0 else "off",
		_atmosphere_text(), "on" if _screen_on else "off", _skin_name()]


func _atmosphere_text() -> String:
	if atmosphere == null:
		return "-"
	if not atmosphere.follow_world:
		return "%s everywhere" % LOOK_NAMES[look_index]
	return "by room, here: %s" % (atmosphere.get_zone().zone_name if atmosphere.get_zone() else "none")
