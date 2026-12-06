class_name HazeShots
extends Node
## Silt haze before / after pictures (needs a window):
## godot --path . res://tools/lookdev_room.tscn -- haze <folder> [level number]
## The natural look stays on throughout (the haze only shows there). From the
## same two spots as the look-dev pictures (the start, beside rock), each
## dark (no pulse), with a pulse's front on its way and its afterglow, haze
## off then on, at game distance (the same camera range the game plays at).

@export var test: LookdevRoom
@export var folder: String = ""
## Level of the world (0-based).
@export var level_number: int = 0
@export var settle_time: float = 0.8
@export var seed_value: int = 4242

var _helper: LevelTestShots


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	_helper = LevelTestShots.new()
	_helper.test = test
	_run.call_deferred()


func _exit_tree() -> void:
	if _helper:
		_helper.free()


func _run() -> void:
	get_window().size = Vector2i(1920, 1080)
	test.builder.forced_seed = seed_value
	test._hud.visible = false
	test._info.visible = false
	test.builder.natural_look = true
	test.start_level(level_number / 3, level_number % 3)
	test.set_creatures_frozen(true)
	for on: bool in [false, true]:
		test.set_haze(on)
		var label: String = "haze_on" if on else "haze_off"
		await _wait(settle_time)
		await _pictures(label, "start")
		_helper._move_players_near_rock()
		test.camera.snap_to_players()
		await _wait(settle_time)
		await _pictures(label, "rock")
	get_tree().quit()


## Dark, the pulse's front on its way, its afterglow.
func _pictures(label: String, spot: String) -> void:
	var pulse := test.echo.get_node("Pulse") as PulseAbility
	await _save("%s_%s_1_dark" % [spot, label])
	await _wait(maxf(pulse.cooldown_left, 0.0) + 0.1)
	await get_tree().physics_frame
	pulse.emit_pulse()
	await _wait(pulse.pulse_expand_time * 0.45)
	await _save("%s_%s_2_pulse_front" % [spot, label])
	await _wait(pulse.pulse_expand_time * 0.55 + 1.0)
	await _save("%s_%s_3_pulse_glow" % [spot, label])
	await _wait(test.sonar.get_lifetime(pulse.pulse_expand_time))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


## The viewport is linear float data (HDR): converted for the PNG.
func _save(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	if image.get_format() != Image.FORMAT_RGBA8 and image.get_format() != Image.FORMAT_RGB8:
		for y: int in image.get_height():
			for x: int in image.get_width():
				image.set_pixel(x, y, image.get_pixel(x, y).linear_to_srgb())
		image.convert(Image.FORMAT_RGB8)
	image.save_png(folder.path_join(file_name + ".png"))
	print("saved ", file_name)
