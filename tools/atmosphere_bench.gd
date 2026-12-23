class_name AtmosphereBench
extends LevelTestShots
## What each atmosphere look costs (needs a window, nothing else running):
## godot --path . res://tools/lookdev_room.tscn -- atmosphere [rounds]
## The largest Ocean level, 1920 x 1080, vsync off, a fixed spawn seed,
## creatures awake, 2 s of warm-up before each count. Every round measures
## the current look, A, B and C (starting with another one each round, so a
## drifting GPU clock spreads evenly), first swimming about without pulses,
## then with a pulse every bench_pulse_every seconds. Prints the averages and
## the cost against the current look.

const SEED: int = 4242


func _ready() -> void:
	bench_time = 4.8
	if bench_runs <= 1:
		bench_runs = 3
	_run.call_deferred()


func _run() -> void:
	get_window().size = Vector2i(1920, 1080)
	var room := test as LookdevRoom
	room.set_creatures_frozen(false)
	room.builder.forced_seed = SEED
	var number: int = _largest_level()
	var results: Dictionary[String, Array] = {}
	for pulses: bool in [false, true]:
		bench_pulses = pulses
		for run: int in bench_runs:
			for step: int in LookdevRoom.LOOK_FILES.size():
				var index: int = (step + run) % LookdevRoom.LOOK_FILES.size()
				room.set_look(index)
				room.atmosphere.apply_now()
				(results.get_or_add(_key(pulses, index), []) as Array).append(await _bench(number, true))
	print("")
	print("ATMOSPHERE BENCH: %s, %s, world level %d, seed %d, %d runs of %.1f s each" % [
		RenderingServer.get_video_adapter_name(), OS.get_processor_name(), number + 1, SEED, bench_runs, bench_time])
	for pulses: bool in [false, true]:
		print("with a pulse every %.1f s" % bench_pulse_every if pulses else "swimming about, no pulses")
		var base: Dictionary = _average(results[_key(pulses, 0)])
		for index: int in LookdevRoom.LOOK_FILES.size():
			var runs: Array = results[_key(pulses, index)]
			var mean: Dictionary = _average(runs)
			var gpu := PackedStringArray()
			for result: Dictionary in runs:
				gpu.append("%.2f" % result["gpu_ms"])
			print("  %-18s %.0f FPS, 1%% low %.0f, frame %.2f ms, CPU %.2f ms, GPU %.2f ms (%+.2f; runs %s), over 16.67 ms: %.1f, draw calls %.0f, video memory %.0f MB" % [
				LookdevRoom.LOOK_NAMES[index], mean["fps"], mean["low_fps"], mean["frame_ms"], mean["cpu_ms"], mean["gpu_ms"],
				mean["gpu_ms"] - base["gpu_ms"], " ".join(gpu), mean["slow"], mean["draw_calls"], mean["video_mb"]])
	get_tree().quit()


func _key(pulses: bool, index: int) -> String:
	return "%s %d" % [pulses, index]


static func _average(runs: Array) -> Dictionary:
	var mean: Dictionary = {}
	for result: Dictionary in runs:
		for key: String in result:
			mean[key] = float(mean.get(key, 0.0)) + float(result[key]) / runs.size()
	return mean
