class_name AtmosphereBench
extends LevelTestShots
## What the atmosphere costs (needs a window, nothing else running):
## godot --path . res://tools/lookdev_room.tscn -- atmosphere [rounds]
## The largest level of the world, 1920 x 1080, vsync off, a fixed spawn seed,
## creatures awake, 2 s of warm-up before each count. Every round measures the
## setups below (starting with another one each round, so a drifting GPU clock
## spreads evenly), first swimming about without pulses, then with a pulse every
## bench_pulse_every seconds:
## - baseline: the world's baseline everywhere, as before any atmosphere;
## - by room: as in the game, every room in its own look;
## - always changing: a new look every CHANGE_EVERY seconds, so a change is
##   running in every frame (in the game: 2.2 s after entering another zone).
## Then the script time of one frame at rest and of one frame during a change.

enum Setup { BASELINE, BY_ROOM, CHANGING }

const SEED: int = 4242
const SETUP_NAMES: Array[String] = ["baseline", "by room (the game)", "always changing"]
## Shorter than Atmosphere.transition_time: the change never ends.
const CHANGE_EVERY: float = 2.0
const TIMED_STEPS: int = 300

var _setup: Setup = Setup.BASELINE
var _change_left: float = 0.0


func _ready() -> void:
	bench_time = 4.8
	if bench_runs <= 1:
		bench_runs = 3
	_run.call_deferred()


func _process(delta: float) -> void:
	super._process(delta)
	if _setup != Setup.CHANGING:
		return
	_change_left -= delta
	if _change_left <= 0.0:
		_change_left = CHANGE_EVERY
		var room := test as LookdevRoom
		room.set_look(room.look_index % (LookdevRoom.LOOK_FILES.size() - 1) + 1)


func _run() -> void:
	get_window().size = Vector2i(1920, 1080)
	var room := test as LookdevRoom
	room.set_creatures_frozen(false)
	room.builder.forced_seed = SEED
	var number: int = _largest_level()
	var results: Dictionary[String, Array] = {}
	var place: String = ""
	for pulses: bool in [false, true]:
		bench_pulses = pulses
		for run: int in bench_runs:
			for step: int in SETUP_NAMES.size():
				_use(room, (step + run) % SETUP_NAMES.size() as Setup)
				(results.get_or_add(_key(pulses, _setup), []) as Array).append(await _bench(number, true))
				if _setup == Setup.BY_ROOM:
					place = room.atmosphere.get_zone().zone_name if room.atmosphere.get_zone() else &"no zone"
	print("")
	print("ATMOSPHERE BENCH: %s, %s, world level %d (%d rooms, shown by room: %s), seed %d, %d runs of %.1f s each" % [
		RenderingServer.get_video_adapter_name(), OS.get_processor_name(), number + 1,
		room.builder.get_definition().rooms.size(), place, SEED, bench_runs, bench_time])
	for pulses: bool in [false, true]:
		print("with a pulse every %.1f s" % bench_pulse_every if pulses else "swimming about, no pulses")
		var base: Dictionary = _average(results[_key(pulses, Setup.BASELINE)])
		for setup: int in SETUP_NAMES.size():
			var runs: Array = results[_key(pulses, setup)]
			var mean: Dictionary = _average(runs)
			var frames := PackedStringArray()
			for result: Dictionary in runs:
				frames.append("%.2f" % result["frame_ms"])
			print("  %-19s frame %.2f ms (%+.2f; runs %s), %.0f FPS, 1%% low %.0f, CPU %.2f ms, GPU %.2f ms (%+.2f), over 16.67 ms: %.1f, draw calls %.0f, video memory %.0f MB" % [
				SETUP_NAMES[setup], mean["frame_ms"], mean["frame_ms"] - base["frame_ms"], " ".join(frames), mean["fps"],
				mean["low_fps"], mean["cpu_ms"], mean["gpu_ms"], mean["gpu_ms"] - base["gpu_ms"], mean["slow"],
				mean["draw_calls"], mean["video_mb"]])
	_time_script(room.atmosphere)
	get_tree().quit()


func _use(room: LookdevRoom, setup: Setup) -> void:
	_setup = setup
	_change_left = 0.0
	match setup:
		Setup.BASELINE:
			room.set_look(0)
		Setup.BY_ROOM:
			room.atmosphere.follow_world = true
	room.atmosphere.apply_now()


## Script time of Atmosphere and everything it tells, per frame.
func _time_script(atmosphere: Atmosphere) -> void:
	_setup = Setup.BASELINE
	var spent: Array[float] = []
	for changing: bool in [false, true]:
		atmosphere.show_only(load(LookdevRoom.LOOK_FILES[1]) as AtmosphereLook)
		atmosphere.apply_now()
		if changing:
			atmosphere.show_only(load(LookdevRoom.LOOK_FILES[2]) as AtmosphereLook)
		var started: int = Time.get_ticks_usec()
		for step: int in TIMED_STEPS:
			atmosphere._process(atmosphere.transition_time / (TIMED_STEPS + 1.0))
		spent.append(float(Time.get_ticks_usec() - started) / 1000.0 / TIMED_STEPS)
	print("script time per frame: at rest %.3f ms, during a change %.3f ms" % [spent[0], spent[1]])


func _key(pulses: bool, setup: int) -> String:
	return "%s %d" % [pulses, setup]


static func _average(runs: Array) -> Dictionary:
	var mean: Dictionary = {}
	for result: Dictionary in runs:
		for key: String in result:
			mean[key] = float(mean.get(key, 0.0)) + float(result[key]) / runs.size()
	return mean
