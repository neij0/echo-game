class_name CombatFeelShots
extends Node
## Pictures of the Guardian's melee (needs a window; --fixed-fps 60 so every
## saved frame is one 60th of a second, whatever the capture costs):
## godot --path . --fixed-fps 60 res://tools/combat_feel_test.tscn -- shots <folder>
## Three sets, all from the same close view:
## - slash_quick_* / slash_finisher_*: the swing frame by frame, into empty
##   space, so the four stages read on their own (anticipation, release,
##   impact-less sweep, fade);
## - hit_*: the frames round a landed hit (sparks, flash, hit stop);
## - exposed_ring_before / _after: the gold Exposed ring with the values it
##   had before the feel pass and with the toned-down ones.

@export var test: CombatFeelTest
@export var folder: String = ""
## How close the camera comes for these pictures (view height in units).
@export var view_size: float = 9.0
@export var settle_time: float = 0.6
## Which way the Guardian swings for the slash pictures: towards the camera
## and a little to the right, so the arc sweeps across the screen in front of
## him and its lie on the ground plane can be seen (the camera looks down the
## +x/+z diagonal).
@export var swing_facing: Vector3 = Vector3(1.0, 0.0, 1.0)
## Frames saved of each swing (every frame of a quick slash, every second
## frame of the longer finisher).
@export var quick_frames: int = 12
@export var finisher_frames: int = 12
@export var finisher_step: int = 2
## Frames saved round a landed hit, and how many of them come before it.
@export var hit_frames: int = 12
@export var hit_lead_frames: int = 2
## Saved as JPEGs this wide (0 = the window's own size), small enough for
## docs/combat_feel/.
@export var picture_width: int = 1280
@export_range(0.0, 1.0) var jpeg_quality: float = 0.85


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	_run.call_deferred()


func _run() -> void:
	get_window().size = Vector2i(1920, 1080)
	test._info.visible = false
	test.camera.min_size = view_size
	test.camera.max_size = view_size
	await _wait(settle_time)

	# The swing on its own: nothing within reach.
	_place(Vector3(0.0, 0.0, 6.4), swing_facing.normalized())
	await _wait(settle_time)
	await _swing_pictures("slash_quick", 0, quick_frames, 1)
	await _wait(0.8)
	await _swing_pictures("slash_finisher", 2, finisher_frames, finisher_step)

	# A landed hit: the sparks, the flash and the hit stop.
	await _wait(0.8)
	_place(test.dummies[1].global_position - Vector3(1.1, 0.0, 0.0), Vector3.RIGHT)
	await _wait(settle_time)
	await _hit_pictures()

	# The Exposed ring, before and after the feel pass.
	await _wait(0.5)
	test.expose_dummies()
	await _wait(0.3)
	for before: bool in [true, false]:
		test.set_old_exposed_ring(before)
		await _wait(0.25)
		await _save("exposed_ring_%s" % ("before" if before else "after"))
	get_tree().quit()


## Both players at `at`, the Guardian facing `facing` (the Echo beside him,
## so her light shows the floor).
func _place(at: Vector3, facing: Vector3) -> void:
	test.guardian.global_position = at
	test.guardian.velocity = Vector3.ZERO
	test.guardian.facing = facing
	test.echo.global_position = at - facing * 1.3
	test.echo.velocity = Vector3.ZERO
	for player: Player in [test.echo, test.guardian]:
		player.reset_physics_interpolation()
	test.camera.snap_to_players()


## One swing of the combo (index 0 = the first quick slash, 2 = the finisher),
## saved frame by frame from the moment it starts. The combo is pressed on
## until that hit is the one being swung, so the pictures never start late.
func _swing_pictures(label: String, index: int, frames: int, step: int) -> void:
	var guard: int = 0
	while test.sword.hit_index != index and guard < 600:
		guard += 1
		if test.sword.hit_index < 0:
			await _press()
		else:
			await get_tree().process_frame
	for i: int in frames:
		for _skipped: int in maxi(step, 1):
			await RenderingServer.frame_post_draw
		_save_now("%s_%02d" % [label, i + 1])


## A quick slash into a dummy: the frames round the moment it lands.
func _hit_pictures() -> void:
	var guard: int = 0
	while test.sword.hit_index < 0 and guard < 600:
		guard += 1
		await _press()
	# The hit lands a moment into the swing (a quick slash has no wind-up).
	for _lead: int in maxi(hit_lead_frames, 0):
		await RenderingServer.frame_post_draw
	for i: int in hit_frames:
		await RenderingServer.frame_post_draw
		_save_now("hit_%02d" % (i + 1))


func _press() -> void:
	_send(true)
	await get_tree().process_frame
	await get_tree().process_frame
	_send(false)
	await get_tree().process_frame


func _send(pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = "p2_action"
	event.pressed = pressed
	Input.parse_input_event(event)


## Real seconds (a hit stop must not stretch the wait).
func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


## Waits for the frame to be drawn, then saves it.
func _save(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	_save_now(file_name)


## Saves the frame that was just drawn (no wait: in a frame-by-frame series
## every awaited frame has to be one picture).
## The viewport is linear float data (HDR): converted for the picture.
func _save_now(file_name: String) -> void:
	var image: Image = get_viewport().get_texture().get_image()
	if image.get_format() != Image.FORMAT_RGBA8 and image.get_format() != Image.FORMAT_RGB8:
		for y: int in image.get_height():
			for x: int in image.get_width():
				image.set_pixel(x, y, image.get_pixel(x, y).linear_to_srgb())
		image.convert(Image.FORMAT_RGB8)
	if picture_width > 0 and image.get_width() > picture_width:
		image.resize(picture_width, roundi(float(image.get_height()) * float(picture_width) / float(image.get_width())),
			Image.INTERPOLATE_LANCZOS)
	image.save_jpg(folder.path_join(file_name + ".jpg"), jpeg_quality)
	print("saved ", file_name)
