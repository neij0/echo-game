extends "res://tools/readability.gd"
## The Echo's soft skin options (CharacterSkinStyle) side by side with the
## current look (needs a window):
## godot --path . --fixed-fps 60 res://tools/echo_skin.tscn -- <folder> [section ...]
## Every matched picture is ONE moment held still and shown in each option in
## turn: same camera, light, exposure, pose and background; only the skin
## changes. Numbers go to measurements/<section>.txt.
## Studio (a neutral grey room of its own, no game light): studio (close-ups in
## a soft and in a grazing light), lights (neutral, warm, cool), motion (Idle,
## swim, turn, camera orbit, consecutive frames + how much they flicker).
## Game (the real Ocean level): zones (A, B, C: dark, pulse, afterglow), dark
## (limbs against the water, as in readability), close (a close-up in the
## game's own light), sequence (pulse, turn, hurt, downed; burnt pixels),
## world (what the skin changes outside her body).
## Alone: bench (without --fixed-fps), video (--fixed-fps 30 --write-movie
## <file.avi>: the four at once), old <shader file>: every body in the game
## with an older character.gdshader against the present one, same frame.
## First word "fuzz": the fur round (Balanced, + rim fix, + fine fuzz, + fuzz
## stronger in places), with two more studio sections: dim (outline against dark
## water, lit from behind), attach (the strands stay on the bending skin,
## measured), steady (single points of skin followed while she moves), far (what is left of the options at the game's distance), and alone: same <shader file> (the first option against an older
## skin shader).

## Which four are compared: the first round, or (first word "fuzz") the fur
## round on top of Balanced.
const FIRST_FILES: Array[String] = ["", "res://vfx/echo_skin_subtle.tres", "res://vfx/echo_skin_balanced.tres",
	"res://vfx/echo_skin_rich.tres"]
const FIRST_NAMES: Array[String] = ["Current", "Subtle", "Balanced", "Rich"]
const FUZZ_FILES: Array[String] = ["res://vfx/echo_skin_balanced.tres", "res://vfx/echo_skin_balanced_rim.tres",
	"res://vfx/echo_skin_balanced_fuzz.tres", "res://vfx/echo_skin_balanced_fuzz_plus.tres"]
const FUZZ_NAMES: Array[String] = ["Balanced", "+ rim fix", "+ fine fuzz", "+ fuzz, stronger"]
const STUDIO_SIZE := Vector2i(720, 720)
const FOV: float = 24.0
const MODEL: PackedScene = preload("res://scenes/characters/echo_final.tscn")
## Close-ups: name, bone, point (the model at rest), camera yaw (0 = in front,
## 90 = her left side) and pitch, height of the picture (world units).
const SHOTS: Array[Array] = [
	["face front", "Head", Vector3(0.0055, 0.84, 0.06), 0.0, 0.0, 0.30],
	["face 3/4", "Head", Vector3(0.0055, 0.84, 0.06), 40.0, 4.0, 0.30],
	["face profile", "Head", Vector3(0.0055, 0.84, 0.05), 88.0, 0.0, 0.30],
	["cheek", "Head", Vector3(0.045, 0.815, 0.085), 48.0, 0.0, 0.13],
	["jaw", "Head", Vector3(0.02, 0.79, 0.085), 30.0, -16.0, 0.14],
	["forehead", "Head", Vector3(0.0055, 0.885, 0.09), 14.0, 16.0, 0.15],
	["neck", "Neck", Vector3(0.0055, 0.75, 0.03), 32.0, 2.0, 0.20],
	["shoulders", "UpperChest", Vector3(0.0055, 0.715, 0.02), 28.0, 14.0, 0.34],
	["left hand", "LeftHand", Vector3(0.315, 0.703, 0.055), 62.0, 4.0, 0.18],
	["right hand", "RightHand", Vector3(-0.304, 0.703, 0.055), -30.0, 10.0, 0.18],
	["back", "UpperChest", Vector3(0.0055, 0.68, -0.02), 172.0, 10.0, 0.42],
	["whole", "Hips", Vector3(0.0055, 0.56, 0.0), 30.0, 12.0, 1.75],
]
## A light: direction it comes from (yaw, pitch), energy.
const SOFT: Array[Array] = [[-38.0, 38.0, 0.44], [55.0, 12.0, 0.17], [165.0, 35.0, 0.22]]
const GRAZING: Array[Array] = [[80.0, 18.0, 0.62]]
const GRAZING_BACK: Array[Array] = [[-150.0, 28.0, 0.7]]
const LIGHTS: Array[Array] = [["neutral", Color(1, 1, 1)], ["warm", Color(1.0, 0.78, 0.52)], ["cool", Color(0.55, 0.78, 1.0)]]

var STYLE_NAMES: Array[String] = FIRST_NAMES
var _fuzz_round: bool = false
var _styles: Array[CharacterSkinStyle] = []
## The studio: its viewport, camera, lights and model.
var _view: SubViewport
var _eye: Camera3D
var _sources: Array[DirectionalLight3D] = []
var _figure: CharacterModel
var _studio_env: Environment
## The shared camera during the last held picture.
var _held_camera: Transform3D


func _run() -> void:
	seed(SEED)
	get_window().size = SCREEN
	_fuzz_round = _sections.has("fuzz")
	_sections.erase("fuzz")
	if _fuzz_round:
		STYLE_NAMES = FUZZ_NAMES
	for file: String in (FUZZ_FILES if _fuzz_round else FIRST_FILES):
		_styles.append(load(file) as CharacterSkinStyle if file != "" else null)
	for folder: String in ["", "sheets", "full", "raw"]:
		if folder == "" or folder == "sheets":
			DirAccess.make_dir_recursive_absolute(_folder.path_join(folder))
	if _sections.has("video"):
		await _section_video()
		get_tree().quit()
		return
	_build_develop()
	var alone: bool = _sections.has("attach") or _sections.has("same") or _sections.has("dim") or _sections.has("far") or _sections.has("steady")
	if alone or _wants("studio") or _wants("lights") or _wants("motion"):
		_open_studio()
		await _wait(1.0)
		_figure.process_mode = Node.PROCESS_MODE_DISABLED
		if _wants("studio"):
			await _section_studio()
		if _wants("lights"):
			await _section_lights()
		if _wants("motion"):
			await _section_motion()
		if _sections.has("dim") or (_fuzz_round and _sections.is_empty()):
			await _section_dim()
		if _sections.has("attach") or (_fuzz_round and _sections.is_empty()):
			await _section_attach()
		if _sections.has("far") or (_fuzz_round and _sections.is_empty()):
			await _section_far()
		if _sections.has("steady") or (_fuzz_round and _sections.is_empty()):
			await _section_steady()
		if _sections.has("same"):
			await _section_same(_sections[_sections.find("same") + 1])
		_view.queue_free()
	if _sections.is_empty() or _wants_game():
		get_tree().process_frame.connect(_follow_looks)
		await _open_game()
		_quiet = true
		_atmosphere = Atmosphere.find(get_tree())
		(_game.get_node("Hud/DebugLabel") as Control).modulate.a = 0.0
		if _wants("zones"):
			await _section_zones()
		if _wants("dark"):
			await _section_contrast()
		if _wants("close"):
			await _section_close()
		if _wants("sequence"):
			await _section_sequence()
		if _wants("world"):
			await _section_world()
		if _sections.has("old"):
			await _section_old(_sections[_sections.find("old") + 1])
		if _sections.has("bench"):
			await _section_skin_bench()
	# A file per section, so sections can run at the same time or again.
	_write_log()
	print("ECHO SKIN: done")
	get_tree().quit()


func _wants_game() -> bool:
	for section: String in ["zones", "dark", "close", "sequence", "world", "old", "bench"]:
		if _sections.has(section):
			return true
	return false


func _write_log() -> void:
	var texts: Dictionary[String, String] = {}
	for line: String in _log:
		var section: String = line.get_slice(" ", 0).trim_suffix(":")
		texts[section] = texts.get(section, "") + line + "\n"
	DirAccess.make_dir_recursive_absolute(_folder.path_join("measurements"))
	for section: String in texts:
		var file := FileAccess.open(_folder.path_join("measurements/%s.txt" % section), FileAccess.WRITE)
		file.store_string(texts[section])


# --- The studio ------------------------------------------------------------------

func _open_studio() -> void:
	_view = _make_studio(STUDIO_SIZE)
	add_child(_view)
	_eye = _view.get_node("Eye") as Camera3D
	_figure = _view.get_node("Figure") as CharacterModel
	_sources.assign(_view.find_children("Light*", "DirectionalLight3D", false, false))
	_studio_env = (_view.get_node("Room") as WorldEnvironment).environment


func _make_studio(size: Vector2i) -> SubViewport:
	var view := SubViewport.new()
	view.size = size
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	var room := WorldEnvironment.new()
	room.name = "Room"
	room.environment = Environment.new()
	room.environment.background_mode = Environment.BG_COLOR
	room.environment.background_color = Color(0.42, 0.42, 0.42)
	room.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	room.environment.ambient_light_color = Color.WHITE
	room.environment.ambient_light_energy = 0.1
	# The game's own tone curve (Darkness), without any world's grade.
	room.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	view.add_child(room)
	for i: int in 3:
		var light := DirectionalLight3D.new()
		light.name = "Light%d" % i
		light.shadow_enabled = i == 0
		light.shadow_blur = 2.0
		light.light_angular_distance = 4.0
		light.directional_shadow_max_distance = 8.0
		light.shadow_bias = 0.03
		view.add_child(light)
	var eye := Camera3D.new()
	eye.name = "Eye"
	eye.fov = FOV
	eye.near = 0.02
	view.add_child(eye)
	var figure := MODEL.instantiate() as CharacterModel
	figure.name = "Figure"
	view.add_child(figure)
	return view


func _light_studio(sources: Array[DirectionalLight3D], setup: Array, tint: Color = Color.WHITE) -> void:
	for i: int in sources.size():
		sources[i].visible = i < setup.size()
		if i >= setup.size():
			continue
		sources[i].light_energy = setup[i][2]
		sources[i].light_color = tint
		sources[i].look_at_from_position(_from_angles(setup[i][0], setup[i][1]), Vector3.ZERO)


static func _from_angles(yaw: float, pitch: float) -> Vector3:
	return Vector3(sin(deg_to_rad(yaw)) * cos(deg_to_rad(pitch)), sin(deg_to_rad(pitch)), cos(deg_to_rad(yaw)) * cos(deg_to_rad(pitch)))


## Where a point of the model at rest is now, carried by one bone.
func _carried(figure: CharacterModel, bone_name: String, point: Vector3) -> Vector3:
	var skeleton: Skeleton3D = figure.get_skeleton()
	var bone: int = skeleton.find_bone(bone_name)
	return skeleton.global_transform * skeleton.get_bone_global_pose(bone) * skeleton.get_bone_global_rest(bone).affine_inverse() * point


func _aim(eye: Camera3D, at: Vector3, yaw: float, pitch: float, height: float) -> void:
	var away: float = height * 0.5 / tan(deg_to_rad(FOV * 0.5))
	eye.look_at_from_position(at + _from_angles(yaw, pitch) * away, at)


## The studio as it is now in every option.
func _in_each_style() -> Array[Image]:
	var images: Array[Image] = []
	for style: CharacterSkinStyle in _styles:
		_figure.set_skin_style(style)
		for frame: int in 2:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image: Image = _view.get_texture().get_image()
		image.convert(Image.FORMAT_RGB8)
		images.append(image)
	return images


func _section_studio() -> void:
	for setup: Array in [["soft", SOFT], ["grazing", GRAZING], ["grazing_from_behind", GRAZING_BACK]]:
		_light_studio(_sources, setup[1])
		var rows: Array[Array] = []
		for shot: Array in SHOTS:
			if setup[0] != "soft" and not shot[0] in ["face front", "face 3/4", "cheek", "neck", "shoulders", "back",
					"jaw" if _fuzz_round else "left hand"]:
				continue
			_aim(_eye, _carried(_figure, shot[1], shot[2]), shot[3], shot[4], shot[5])
			var images: Array[Image] = await _in_each_style()
			rows.append([shot[0], images])
			_note("studio %s, %s: brightest 1 %% / clipped share: %s" % [setup[0], shot[0], _brightness_report(images)])
		var part: int = 0
		while part * 4 < rows.size():
			await _board("studio_%s_%d" % [setup[0], part + 1], rows.slice(part * 4, part * 4 + 4), Vector2(600, 600))
			part += 1


## Level of the brightest 1 % (0-255) and share of pixels with a channel at 254+.
func _brightness_report(images: Array[Image]) -> String:
	var parts := PackedStringArray()
	for i: int in images.size():
		var data: PackedByteArray = images[i].get_data()
		var counts := PackedInt32Array()
		counts.resize(256)
		var clipped: int = 0
		var sum: int = 0
		var pixels: int = data.size() / 3
		for p: int in range(0, data.size(), 3):
			var bright: int = (data[p] * 54 + data[p + 1] * 183 + data[p + 2] * 19) >> 8
			counts[bright] += 1
			sum += bright
			clipped += 1 if maxi(data[p], maxi(data[p + 1], data[p + 2])) >= 254 else 0
		var level: int = 255
		var above: int = counts[255]
		while above < pixels / 100 and level > 0:
			level -= 1
			above += counts[level]
		parts.append("%s %d / %.2f %%, mean %.1f" % [STYLE_NAMES[i], level, 100.0 * clipped / pixels, float(sum) / pixels])
	return ", ".join(parts)


func _section_lights() -> void:
	for shot: Array in [SHOTS[1], SHOTS[7], SHOTS[11]]:
		_aim(_eye, _carried(_figure, shot[1], shot[2]), shot[3], shot[4], shot[5])
		var rows: Array[Array] = []
		for light: Array in LIGHTS:
			_light_studio(_sources, SOFT, light[1])
			_studio_env.ambient_light_color = light[1]
			rows.append([light[0], await _in_each_style()])
		_studio_env.ambient_light_color = Color.WHITE
		await _board("lights_%s" % (shot[0] as String).replace("/", "").replace(" ", "_"), rows, Vector2(600, 600))


## The shaded side against dark water, lit only from behind: how far the
## outline of the skin stands out, and how cyan it is.
func _section_dim() -> void:
	var gray: Color = _studio_env.background_color
	var ambient: float = _studio_env.ambient_light_energy
	_studio_env.background_color = Color(0.012, 0.045, 0.085)
	_studio_env.ambient_light_color = Color(0.35, 0.65, 1.0)
	_studio_env.ambient_light_energy = 0.045
	_light_studio(_sources, [[-150.0, 30.0, 0.32], [120.0, 40.0, 0.12]])
	var rows: Array[Array] = []
	for shot: Array in [["jaw 3/4", "Head", Vector3(0.0055, 0.81, 0.06), 48.0, -4.0, 0.24], ["jaw, other side", "Head", Vector3(0.0055, 0.81, 0.06), -48.0, -4.0, 0.24],
			["profile", "Head", Vector3(0.0055, 0.83, 0.04), 90.0, 0.0, 0.30], ["back of the head", "Head", Vector3(0.0055, 0.83, 0.04), 35.0, 8.0, 0.30]]:
		if shot[0] == "back of the head":
			# Seen from behind, lit from the front.
			_light_studio(_sources, [[20.0, 30.0, 0.32], [-60.0, 40.0, 0.12]])
			shot[3] = 200.0
		_aim(_eye, _carried(_figure, shot[1], shot[2]), shot[3], shot[4], shot[5])
		var images: Array[Image] = await _in_each_style()
		rows.append([shot[0], images])
		var band: PackedInt32Array = await _outline_band()
		var parts := PackedStringArray()
		for i: int in images.size():
			var data: PackedByteArray = images[i].get_data()
			var sum: float = 0.0
			var cast: float = 0.0
			var lost: int = 0
			for p: int in band:
				var level: float = data[p] * 0.2126 + data[p + 1] * 0.7152 + data[p + 2] * 0.0722
				var water: float = data[0] * 0.2126 + data[1] * 0.7152 + data[2] * 0.0722
				sum += level - water
				cast += data[p + 2] - data[p]
				lost += 1 if level - water < 12.0 else 0
			var count: float = maxf(band.size(), 1.0)
			parts.append("%s %.1f, blue over red %.1f, lost in the water %.1f %%" % [STYLE_NAMES[i], sum / count, cast / count, 100.0 * lost / count])
		_note("dim %s: outline above the water (0-255): %s" % [shot[0], "; ".join(parts)])
	await _board("dim_back_light", rows, Vector2(600, 600))
	_studio_env.background_color = gray
	_studio_env.ambient_light_color = Color.WHITE
	_studio_env.ambient_light_energy = ambient


## The skin's pixels (byte offsets) 2 to 5 pixels inside the edge towards the
## open water.
func _outline_band() -> PackedInt32Array:
	var skin: ShaderMaterial = _figure.get_skin_materials()[0]
	skin.set_shader_parameter("flash_color", Vector3(50.0, 0.0, 0.0))
	skin.set_shader_parameter("flash_amount", 1.0)
	for frame: int in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = _view.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	skin.set_shader_parameter("flash_amount", 0.0)
	var data: PackedByteArray = image.get_data()
	var wide: int = image.get_width()
	var band := PackedInt32Array()
	for y: int in range(6, image.get_height() - 6):
		for x: int in range(6, wide - 6):
			var at: int = (y * wide + x) * 3
			if data[at] < 200 or data[at + 1] > 90:
				continue
			for step: Vector2i in [Vector2i(5, 0), Vector2i(-5, 0), Vector2i(0, 5), Vector2i(0, -5)]:
				var out: int = ((y + step.y) * wide + x + step.x) * 3
				if data[out] == data[0] and data[out + 1] == data[1] and data[out + 2] == data[2]:
					band.append(at)
					break
	return band


## Whether the strands stay on the skin while the skeleton bends it: a picture
## of the place the shader looks them up with is read at points of the skin
## moved by their own bones here, and compared with where they are at rest.
func _section_attach() -> void:
	var skin: ShaderMaterial = _figure.get_skin_materials()[0]
	var part := _figure.find_child("Cube", true, false) as MeshInstance3D
	var arrays: Array = part.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var probe := Shader.new()
	# Its place at rest as a colour, unlit: 0 to 1 every 5 cm, so the picture's
	# half floats round it by 0.02 mm at most.
	probe.code = "shader_type spatial;\nrender_mode unshaded, fog_disabled;\n#include \"res://shaders/soft_skin.gdshaderinc\"\n" \
		+ "void vertex() { skin_rest_point = skin_get_rest(VERTEX_ID); }\n" \
		+ "void fragment() { ALBEDO = fract(skin_rest_point * 20.0); }\n"
	var whole := Shader.new()
	whole.code = probe.code.replace("fract(skin_rest_point * 20.0)", "skin_rest_point + vec3(1.0)")
	var size := Vector2i(1024, 1024)
	_view.size = size
	_view.msaa_3d = Viewport.MSAA_DISABLED
	_view.use_hdr_2d = true
	_studio_env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var others: Array[MeshInstance3D] = []
	for node: Node in _figure.find_children("*", "MeshInstance3D", true, false):
		if node != part and (node as MeshInstance3D).visible:
			(node as MeshInstance3D).visible = false
			others.append(node as MeshInstance3D)
	var areas: Array[Array] = [["shoulders", ["LeftShoulder", "RightShoulder", "LeftUpperArm", "RightUpperArm"]], ["neck", ["Neck"]],
		["face and head", ["Head"]], ["chest", ["UpperChest", "Chest"]]]
	var skeleton: Skeleton3D = _figure.get_skeleton()
	var binds: Array[int] = []
	for bind: int in part.skin.get_bind_count():
		binds.append(skeleton.find_bone(part.skin.get_bind_name(bind)))
	for move: String in ["idle", "swim", "turn", "arms bent by hand"]:
		_figure.preview_speed = 5.0 if move in ["swim", "turn"] else 0.0
		_figure.preview_facing = Vector3.BACK
		await _step_figure(40)
		var errors: Array[PackedFloat32Array] = [[], [], [], []]
		var slides: Array[PackedFloat32Array] = [[], [], [], []]
		for frame: int in 10:
			if move == "turn":
				_figure.preview_facing = _from_angles(150.0, 0.0)
			await _step_figure(3)
			if move == "arms bent by hand":
				# Far past any animation: arms up and forward, head turned.
				var turn: float = deg_to_rad(frame * 8.0)
				for bend: Array in [["LeftUpperArm", Vector3(0.0, 0.0, 1.0), 1.0], ["RightUpperArm", Vector3(0.0, 0.0, 1.0), -1.0], ["Neck", Vector3(0.0, 1.0, 0.0), 0.6]]:
					var bone: int = skeleton.find_bone(bend[0])
					skeleton.set_bone_pose_rotation(bone, Quaternion(bend[1] as Vector3, turn * float(bend[2])) * skeleton.get_bone_pose_rotation(bone))
			skeleton.force_update_all_bone_transforms()
			var moved: Array[Transform3D] = []
			for bind: int in part.skin.get_bind_count():
				moved.append(skeleton.get_bone_global_pose(binds[bind]) * part.skin.get_bind_pose(bind))
			var yaw: float = [20.0, -30.0, 60.0, 150.0][frame % 4]
			_aim(_eye, _carried(_figure, "Neck", Vector3(0.0055, 0.77, 0.03)), yaw, 12.0, 0.62)
			skin.shader = probe
			for wait: int in 2:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var image: Image = _view.get_texture().get_image()
			# The same without the repeat (rounds by 1 mm): which part of her a
			# pixel shows, when an arm is in front of the point.
			skin.shader = whole
			for wait: int in 2:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var parts_shown: Image = _view.get_texture().get_image()
			skin.shader = CharacterModel.SKIN_SHADER
			for triangle: int in range(0, indices.size(), 3):
				var rest := Vector3.ZERO
				var now := Vector3.ZERO
				var facing := Vector3.ZERO
				var weight_of: Dictionary[String, float] = {}
				for corner: int in 3:
					var vertex: int = indices[triangle + corner]
					rest += vertices[vertex] / 3.0
					for i: int in range(vertex * 4, vertex * 4 + 4):
						now += moved[bones[i]] * vertices[vertex] * weights[i] / 3.0
						facing += moved[bones[i]].basis * normals[vertex] * weights[i]
						var bone_name: String = part.skin.get_bind_name(bones[i])
						weight_of[bone_name] = weight_of.get(bone_name, 0.0) + weights[i] / 3.0
				var area: int = -1
				for i: int in areas.size():
					var share: float = 0.0
					for bone_name: String in areas[i][1]:
						share += weight_of.get(bone_name, 0.0)
					if share > 0.4:
						area = i
						break
				if area < 0:
					continue
				var world: Vector3 = skeleton.global_transform * now
				if (skeleton.global_basis * facing).normalized().dot((_eye.global_position - world).normalized()) < 0.5:
					continue
				var spot: Vector2 = _eye.unproject_position(world)
				var pixel := Vector2i(spot)
				if not Rect2i(Vector2i.ZERO, size).has_point(pixel):
					continue
				var color: Color = image.get_pixelv(pixel)
				var shown: Color = parts_shown.get_pixelv(pixel)
				# Another part of her (an arm) in front of it?
				if (Vector3(shown.r, shown.g, shown.b) - Vector3.ONE).distance_to(rest) > 0.02:
					continue
				var apart := Vector3(color.r, color.g, color.b) - rest * 20.0
				apart = (apart - apart.round()) / 20.0
				errors[area].append(apart.length() * 1000.0)
				# What detail tied to the bent position would have slid by.
				slides[area].append(now.distance_to(rest) * 1000.0)
		var parts := PackedStringArray()
		for i: int in areas.size():
			errors[i].sort()
			slides[i].sort()
			var count: int = errors[i].size()
			if count > 0:
				parts.append("%s %d points, off by %.2f mm (middle) / %.2f mm (95 %%), the skin itself moved %.0f mm" % [areas[i][0], count,
					errors[i][count / 2], errors[i][count * 95 / 100], slides[i][count / 2]])
		_note("attach %s (a pixel is %.2f mm): %s" % [move, 620.0 / 1024.0 / _figure.model_scale, "; ".join(parts)])
	for other: MeshInstance3D in others:
		other.visible = true
	_view.size = STUDIO_SIZE
	_view.msaa_3d = Viewport.MSAA_4X
	_view.use_hdr_2d = false
	_studio_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC


## Shimmer: points of the skin are followed through consecutive close-up frames
## (moved by their own bones here), and the brightness of each is compared with
## the mean of the frame before and after. Strands that are fixed to the skin
## and never sparkle add next to nothing to what the plain option shows.
func _section_steady() -> void:
	_light_studio(_sources, GRAZING)
	var part := _figure.find_child("Cube", true, false) as MeshInstance3D
	var arrays: Array = part.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var skeleton: Skeleton3D = _figure.get_skeleton()
	for move: Array in [["idle", "Head", Vector3(0.03, 0.82, 0.08), 40.0, 0.2], ["orbit", "Head", Vector3(0.03, 0.82, 0.08), 0.0, 0.2],
			["swim", "UpperChest", Vector3(0.04, 0.74, 0.03), 40.0, 0.26], ["turn", "Neck", Vector3(0.0055, 0.77, 0.03), 30.0, 0.26]]:
		_figure.preview_speed = 5.0 if move[0] in ["swim", "turn"] else 0.0
		_figure.preview_facing = Vector3.BACK
		await _step_figure(60)
		# Per option: vertex -> its brightness in the frames so far (-1 = unseen).
		var paths: Array[Array] = [[], [], [], []]
		for frame: int in 24:
			if move[0] == "turn":
				_figure.preview_facing = _from_angles(150.0, 0.0)
			await _step_figure(1)
			_aim(_eye, _carried(_figure, move[1], move[2]), float(move[3]) + (frame * 1.5 if move[0] == "orbit" else 0.0), 6.0, move[4])
			var images: Array[Image] = await _in_each_style()
			var moved: Array[Transform3D] = []
			for bind: int in part.skin.get_bind_count():
				moved.append(skeleton.get_bone_global_pose(skeleton.find_bone(part.skin.get_bind_name(bind))) * part.skin.get_bind_pose(bind))
			for option: int in 4:
				var row := PackedFloat32Array()
				row.resize(vertices.size())
				row.fill(-1.0)
				paths[option].append(row)
			for vertex: int in vertices.size():
				var now := Vector3.ZERO
				var facing := Vector3.ZERO
				for i: int in range(vertex * 4, vertex * 4 + 4):
					if weights[i] > 0.0:
						now += moved[bones[i]] * vertices[vertex] * weights[i]
						facing += moved[bones[i]].basis * normals[vertex] * weights[i]
				var world: Vector3 = skeleton.global_transform * now
				if (skeleton.global_basis * facing).normalized().dot((_eye.global_position - world).normalized()) < 0.45:
					continue
				var spot: Vector2 = _eye.unproject_position(world) - Vector2(0.5, 0.5)
				if spot.x < 2.0 or spot.y < 2.0 or spot.x > STUDIO_SIZE.x - 3.0 or spot.y > STUDIO_SIZE.y - 3.0:
					continue
				var pixel := Vector2i(spot)
				var share: Vector2 = spot - Vector2(pixel)
				for option: int in 4:
					var top: float = lerpf(images[option].get_pixelv(pixel).get_luminance(), images[option].get_pixelv(pixel + Vector2i(1, 0)).get_luminance(), share.x)
					var low: float = lerpf(images[option].get_pixelv(pixel + Vector2i(0, 1)).get_luminance(), images[option].get_pixelv(pixel + Vector2i(1, 1)).get_luminance(), share.x)
					paths[option][frame][vertex] = lerpf(top, low, share.y) * 255.0
		var report := PackedStringArray()
		var used: int = 0
		for option: int in 4:
			var jumps := PackedFloat32Array()
			for frame: int in range(1, 23):
				for vertex: int in vertices.size():
					var a: float = paths[option][frame - 1][vertex]
					var b: float = paths[option][frame][vertex]
					var c: float = paths[option][frame + 1][vertex]
					if a >= 0.0 and b >= 0.0 and c >= 0.0:
						jumps.append(absf(b - (a + c) * 0.5))
			jumps.sort()
			used = jumps.size()
			var sum: float = 0.0
			for value: float in jumps:
				sum += value / used
			report.append("%s mean %.2f, 99 %% under %.1f" % [STYLE_NAMES[option], sum, jumps[used * 99 / 100]])
		_note("steady %s: how much a point of skin jumps against the frames beside it (0-255, %d readings): %s" % [move[0], used, "; ".join(report)])
	_figure.preview_speed = 0.0
	_figure.preview_facing = Vector3.BACK


## From the game's distance to a close-up: how much each option differs from
## the first one (values of the picture, and the most by which one does).
func _section_far() -> void:
	_light_studio(_sources, SOFT)
	for pixel: float in [0.019, 0.013, 0.005, 0.004, 0.003, 0.002, 0.001, 0.0005]:
		_aim(_eye, _carried(_figure, "Head", Vector3(0.0055, 0.82, 0.05)), 30.0, 30.0, pixel * STUDIO_SIZE.y)
		var images: Array[Image] = await _in_each_style()
		var first: PackedByteArray = images[0].get_data()
		var parts := PackedStringArray()
		for i: int in range(1, images.size()):
			var data: PackedByteArray = images[i].get_data()
			var different: int = 0
			var most: int = 0
			for p: int in (0 if data == first else data.size()):
				different += 1 if data[p] != first[p] else 0
				most = maxi(most, absi(data[p] - first[p]))
			parts.append("%s %d, by at most %d of 255" % [STYLE_NAMES[i], different, most])
		_note("far %.4f units a pixel%s: values that differ from %s: %s" % [pixel, " (the game camera)" if pixel == 0.013 else "", STYLE_NAMES[0], "; ".join(parts)])


## The first style with an older character_skin.gdshader (its includes pasted
## in) against the present one: an option that is "untouched" must stay so.
func _section_same(file: String) -> void:
	var old := Shader.new()
	old.code = FileAccess.get_file_as_string(file)
	var skin: ShaderMaterial = _figure.get_skin_materials()[0]
	for setup: Array in [["soft", SOFT], ["grazing", GRAZING], ["from behind", GRAZING_BACK]]:
		_light_studio(_sources, setup[1])
		for shot: Array in [SHOTS[1], SHOTS[7], SHOTS[11]]:
			_aim(_eye, _carried(_figure, shot[1], shot[2]), shot[3], shot[4], shot[5])
			_figure.set_skin_style(_styles[0])
			var images: Array[Image] = []
			for shader: Shader in [CharacterModel.SKIN_SHADER, old]:
				skin.shader = shader
				for frame: int in 3:
					await get_tree().process_frame
				await RenderingServer.frame_post_draw
				images.append(_view.get_texture().get_image())
				images[-1].convert(Image.FORMAT_RGB8)
			var a: PackedByteArray = images[0].get_data()
			var b: PackedByteArray = images[1].get_data()
			var different: int = 0
			var most: int = 0
			for i: int in (0 if a == b else a.size()):
				different += 1 if a[i] != b[i] else 0
				most = maxi(most, absi(a[i] - b[i]))
			_note("same %s, %s, now / old: %d of %d values differ, by at most %d of 255" % [setup[0], shot[0], different, a.size(), most])
	skin.shader = CharacterModel.SKIN_SHADER


## Consecutive frames of movement: every frame is held still and shown in each
## option, then the next.
func _section_motion() -> void:
	_light_studio(_sources, SOFT)
	var moves: Array[Array] = [["idle", "Head", Vector3(0.0055, 0.82, 0.05), 35.0, 0.36, 48],
		["orbit", "Head", Vector3(0.0055, 0.82, 0.05), 0.0, 0.36, 48],
		["swim", "Hips", Vector3(0.0055, 0.62, 0.0), 40.0, 1.5, 48],
		["turn", "Hips", Vector3(0.0055, 0.62, 0.0), 0.0, 1.5, 48]]
	if _fuzz_round:
		moves.append(["swim_shoulder", "UpperChest", Vector3(0.05, 0.735, 0.03), 40.0, 0.3, 48])
		moves.append(["turn_neck", "Neck", Vector3(0.0055, 0.76, 0.03), 30.0, 0.3, 48])
	for move: Array in moves:
		_figure.preview_speed = 5.0 if move[0].begins_with("swim") or move[0].begins_with("turn") else 0.0
		_figure.preview_facing = Vector3.BACK
		await _step_figure(60)
		var last: Array[PackedByteArray] = [PackedByteArray(), PackedByteArray(), PackedByteArray(), PackedByteArray()]
		var before: Array[PackedByteArray] = last.duplicate()
		var flicker: Array[PackedFloat32Array] = [[], [], [], []]
		var rows: Array[Array] = [["", [] as Array[Image]], ["", [] as Array[Image]], ["", [] as Array[Image]], ["", [] as Array[Image]]]
		var held: Vector3 = _carried(_figure, move[1], move[2])
		for frame: int in int(move[5]):
			if move[0].begins_with("turn"):
				_figure.preview_facing = _from_angles(150.0 if frame > 4 else 0.0, 0.0)
			await _step_figure(1)
			# The camera stands still (or circles): what moves is her. This close
			# it follows the place it looks at.
			if move[4] < 0.32:
				held = _carried(_figure, move[1], move[2])
			_aim(_eye, held, float(move[3]) + (frame * 1.5 if move[0] == "orbit" else 0.0), 6.0, move[4])
			var images: Array[Image] = await _in_each_style()
			for i: int in images.size():
				if frame % 6 == 0:
					(rows[i][1] as Array[Image]).append(images[i])
					rows[i][0] = STYLE_NAMES[i]
				var gray: Image = images[i].duplicate()
				gray.convert(Image.FORMAT_L8)
				var data: PackedByteArray = gray.get_data()
				if frame >= 2:
					flicker[i].append(_flicker(before[i], last[i], data))
				before[i] = last[i]
				last[i] = data
		var parts := PackedStringArray()
		for i: int in flicker.size():
			var sum: float = 0.0
			var worst: float = 0.0
			for value: float in flicker[i]:
				sum += value / flicker[i].size()
				worst = maxf(worst, value)
			parts.append("%s %.2f (worst %.2f)" % [STYLE_NAMES[i], sum, worst])
		_note("motion %s: pixels that jump against the frames before and after, per 1000: %s" % [move[0], ", ".join(parts)])
		await _board("motion_%s" % move[0], rows, Vector2(320, 320), "every 6th frame of %d" % move[5])
	_figure.preview_speed = 0.0
	_figure.preview_facing = Vector3.BACK
	await _step_figure(90)


func _step_figure(frames: int) -> void:
	# From the start of a frame: after a picture the nodes of this frame have
	# already run, and she would be stopped again before she moved.
	await get_tree().process_frame
	_figure.process_mode = Node.PROCESS_MODE_INHERIT
	for frame: int in frames:
		await get_tree().process_frame
	_figure.process_mode = Node.PROCESS_MODE_DISABLED


## Pixels (per 1000) that stand out by more than 12 of 255 from both the frame
## before and the frame after, the same way: a flash of one frame.
static func _flicker(a: PackedByteArray, b: PackedByteArray, c: PackedByteArray) -> float:
	var count: int = 0
	for i: int in range(0, b.size(), 2):
		var one: int = b[i] - a[i]
		var two: int = b[i] - c[i]
		if (one > 12 and two > 12) or (one < -12 and two < -12):
			count += 1
	return 2000.0 * count / b.size()


# --- The game --------------------------------------------------------------------

## The game as it is now (paused) in every option, linear.
func _game_in_each(settle: int = 3) -> Array[Image]:
	var images: Array[Image] = []
	get_tree().paused = true
	# The shared camera goes on easing and shaking while the game is held.
	var camera_mode: Node.ProcessMode = _camera.process_mode
	_camera.process_mode = Node.PROCESS_MODE_DISABLED
	var place: Transform3D = _camera.global_transform
	for style: CharacterSkinStyle in _styles:
		_model().set_skin_style(style)
		for frame: int in settle:
			await get_tree().process_frame
		images.append(await _raw())
	_model().set_skin_style(_styles[0])
	if _camera.global_transform != place:
		push_error("the camera moved between the options")
	_held_camera = place
	_camera.process_mode = camera_mode
	get_tree().paused = false
	# On to the start of a frame, so the next one really runs.
	await get_tree().process_frame
	return images


## Where a point was on the last held picture.
func _on_picture(at: Vector3) -> Vector2:
	var now: Transform3D = _camera.global_transform
	_camera.global_transform = _held_camera
	var spot: Vector2 = _camera.unproject_position(at)
	_camera.global_transform = now
	return spot


func _cut(raw: Image, at: Vector3, size: Vector2i) -> Image:
	var middle: Vector2i = Vector2i(_on_picture(at)).clamp(size / 2, SCREEN - size / 2)
	return await _develop_image(raw.get_region(Rect2i(middle - size / 2, size)))


func _section_zones() -> void:
	for zone: Array in ZONES:
		await _enter(zone[0])
		var rows: Array[Array] = []
		for step: String in ["dark", "pulse", "afterglow"]:
			if step == "pulse":
				await _pulse_here()
				await _wait(0.3)
			elif step == "afterglow":
				await _wait(0.9)
			var row: Array[Image] = []
			for raw: Image in await _game_in_each():
				row.append(await _cut(raw, _echo.global_position + Vector3(0.0, 0.6, 0.0) + _screen_right() * 0.6, Vector2i(420, 320)))
			rows.append([step, row])
		await _board("zone_%s_game_camera" % zone[1], rows, Vector2(840, 640))
		await _wait(5.0)


## The limbs against the water in the dark, measured as in readability.gd.
func _section_contrast() -> void:
	for zone: Array in ZONES:
		await _enter(zone[0])
		_place(_guardian, _echo.global_position - _screen_right() * 9.0)
		var snow := _game.get_node("MarineSnow") as Node3D
		snow.visible = false
		var rows: Array[Array] = []
		for facing: Array in [["front", _screen_down()], ["side", _screen_right()], ["back", -_screen_down()]]:
			_echo.facing = facing[1]
			await _wait(1.0)
			var row: Array[Image] = []
			var parts := PackedStringArray()
			var raws: Array[Image] = await _game_in_each()
			for i: int in raws.size():
				parts.append("%s: %s" % [STYLE_NAMES[i], _limb_contrast(raws[i])])
				row.append(await _cut(raws[i], _echo.global_position + Vector3.UP * 0.6, Vector2i(220, 220)))
			_note("dark %s %s: %s" % [zone[1], facing[0], "; ".join(parts)])
			rows.append([facing[0], row])
		await _board("dark_%s" % zone[1], rows, Vector2(660, 660))
		snow.visible = true


## A cutscene-like close-up in the game: its darkness, her own lights, no more.
func _section_close() -> void:
	for zone: Array in ZONES:
		await _enter(zone[0])
		_place(_guardian, _echo.global_position - _screen_right() * 6.0)
		(_game.get_node("Hud") as CanvasLayer).visible = false
		await _wait(1.0)
		var eye := Camera3D.new()
		eye.fov = FOV
		eye.near = 0.02
		add_child(eye)
		var rows: Array[Array] = []
		var front: float = rad_to_deg(atan2(_echo.facing.x, _echo.facing.z))
		# Her FaceLight is set for the game's distance, through the fog: this
		# close it burns her out whatever the skin. The first row shows that;
		# the others dim it (these pictures only) to judge the skin.
		var face_light := _echo.get_node("FaceLight") as FaceLight
		var full: float = face_light.base_energy
		for index: int in [-1, 0, 1, 7]:
			var shot: Array = SHOTS[maxi(index, 0)]
			face_light.base_energy = full * (1.0 if index == -1 else 0.2)
			_aim(eye, _carried(_model(), shot[1], shot[2]), front + float(shot[3]), shot[4], shot[5])
			eye.make_current()
			for frame: int in 2:
				await get_tree().process_frame
			var row: Array[Image] = []
			for raw: Image in await _game_in_each(6):
				row.append(await _develop_image(raw.get_region(Rect2i(SCREEN / 2 - Vector2i(540, 540), Vector2i(1080, 1080)))))
			rows.append([shot[0] + (", light as in play" if index == -1 else ""), row])
			if _fuzz_round and zone[1] == "A" and index == 1:
				await _close_pulse()
			_note("close %s, %s, %s: brightest 1 %% / clipped share: %s" % [zone[1], shot[0],
				"her light as in play" if index == -1 else "her light at a fifth", _brightness_report(row)])
		face_light.base_energy = full
		_camera.make_current()
		eye.queue_free()
		(_game.get_node("Hud") as CanvasLayer).visible = true
		await _board("close_in_game_%s" % zone[1], rows, Vector2(600, 600))


## The same close-up through a sonar pulse, frame by frame.
func _close_pulse() -> void:
	var rows: Array[Array] = []
	var last: Array[PackedByteArray] = [PackedByteArray(), PackedByteArray(), PackedByteArray(), PackedByteArray()]
	var before: Array[PackedByteArray] = last.duplicate()
	var flicker: Array[float] = [0.0, 0.0, 0.0, 0.0]
	for i: int in 4:
		rows.append([STYLE_NAMES[i], [] as Array[Image]])
	(_game.get_node("MarineSnow") as Node3D).visible = false
	_echo_pulse_now()
	for frame: int in 24:
		await get_tree().process_frame
		var raws: Array[Image] = await _game_in_each(2)
		for i: int in 4:
			var image: Image = await _develop_image(raws[i].get_region(Rect2i(SCREEN / 2 - Vector2i(540, 540), Vector2i(1080, 1080))))
			if frame % 3 == 0:
				(rows[i][1] as Array[Image]).append(image)
			var gray: Image = image.duplicate()
			gray.convert(Image.FORMAT_L8)
			var data: PackedByteArray = gray.get_data()
			# Not the flash itself: for one frame it brightens everything.
			if frame >= 4:
				flicker[i] += _flicker(before[i], last[i], data) / 20.0
			before[i] = last[i]
			last[i] = data
	(_game.get_node("MarineSnow") as Node3D).visible = true
	var parts := PackedStringArray()
	for i: int in 4:
		parts.append("%s %.2f" % [STYLE_NAMES[i], flicker[i]])
	_note("close in a pulse: pixels that jump against the frames before and after, per 1000, after the flash: %s" % ", ".join(parts))
	await _board("close_in_a_pulse", rows, Vector2(320, 320), "every 3rd frame of 24")


## Moving in the game, each shown frame held and shown in every option.
func _section_sequence() -> void:
	await _enter(ZONES[0][0])
	await _game_sequence("pulse", [0, 2, 4, 6, 9, 14, 24, 40], func(frame: int) -> void:
		if frame == 0:
			_echo_pulse_now())
	await _wait(5.0)
	await _game_sequence("hurt", [0, 1, 2, 3, 5, 7, 9, 12], func(frame: int) -> void:
		if frame == 0:
			_hurt(_echo, _screen_right()))
	await _wait(1.0)
	await _game_sequence("hurt_in_a_pulse", [0, 3, 6, 8, 10, 12, 14, 18], func(frame: int) -> void:
		if frame == 0:
			_echo_pulse_now()
		if frame == 6:
			_hurt(_echo, _screen_right()))
	await _wait(5.0)
	var spot: Vector3 = _open_spot(_screen_right(), 6.0, -_screen_right(), 6.0)
	_place(_echo, spot)
	_place(_guardian, spot - _screen_right() * 3.0)
	_camera.snap_to_players()
	await _wait(1.0)
	_hold(_screen_right())
	await _wait(0.5)
	await _game_sequence("swim_and_reverse", [0, 6, 12, 18, 24, 30, 36, 44], func(frame: int) -> void:
		if frame == 8:
			_hold(-_screen_right()))
	_release()
	await _wait(1.0)
	await _game_sequence("downed", [0, 4, 8, 12, 18, 26, 40, 60], func(frame: int) -> void:
		if frame == 2:
			_echo.health.down(PlayerHealth.Cause.CREATURE))
	_echo.health.revive()
	_echo.health.refill()
	_protect()
	await _wait(1.0)


func _game_sequence(label: String, shown: Array[int], act: Callable) -> void:
	var rows: Array[Array] = []
	var worst: Array[float] = [0.0, 0.0, 0.0, 0.0]
	for i: int in _styles.size():
		rows.append([STYLE_NAMES[i], [] as Array[Image]])
	await get_tree().physics_frame
	for frame: int in shown[shown.size() - 1] + 1:
		act.call(frame)
		await get_tree().process_frame
		if not frame in shown:
			continue
		var at: Vector3 = _echo.global_position + Vector3.UP * 0.65
		var raws: Array[Image] = await _game_in_each(2)
		for i: int in raws.size():
			worst[i] = maxf(worst[i], _burnt(raws[i], _on_picture(at)))
			(rows[i][1] as Array[Image]).append(await _cut(raws[i], at, Vector2i(200, 200)))
	var parts := PackedStringArray()
	for i: int in worst.size():
		parts.append("%s %.1f %%" % [STYLE_NAMES[i], worst[i] * 100.0])
	_note("sequence %s: picture round her burnt white, worst frame: %s" % [label, ", ".join(parts)])
	await _board("game_%s" % label, rows, Vector2(400, 400), "frames %s" % str(shown))


## What the skin changes away from her body: nothing may, it lights nothing.
func _section_world() -> void:
	for zone: Array in ZONES:
		await _enter(zone[0])
		var creature: Creature = _bring(0, _echo.global_position - _screen_right() * 3.2)
		await _wait(0.6)
		(_game.get_node("MarineSnow") as Node3D).visible = false
		get_tree().paused = true
		var images: Array[Image] = []
		# The first look twice: the fog's own noise is the yardstick.
		for i: int in [0, 0, 1, 2, 3]:
			_model().set_skin_style(_styles[i])
			for frame: int in 40:
				await get_tree().process_frame
			images.append(await _raw())
		_model().set_skin_style(null)
		get_tree().paused = false
		(_game.get_node("MarineSnow") as Node3D).visible = true
		var her: Vector2 = _camera.unproject_position(_echo.global_position + Vector3.UP * 0.65)
		var parts := PackedStringArray()
		for i: int in range(1, images.size()):
			var most: float = 0.0
			var sum: float = 0.0
			var count: int = 0
			for y: int in range(4, SCREEN.y, 12):
				for x: int in range(4, SCREEN.x, 12):
					if Vector2(x, y).distance_to(her) < 130.0:
						continue
					var change: float = absf(_brightness(images[i], x, y, 1) - _brightness(images[0], x, y, 1))
					most = maxf(most, change)
					sum += change
					count += 1
			parts.append("%s mean %.3f most %.2f" % [["", STYLE_NAMES[0] + " again", STYLE_NAMES[1], STYLE_NAMES[2], STYLE_NAMES[3]][i], sum / count, most])
		_note("world %s: change of brightness away from her body (0-255): %s; creature body %s" % [zone[1], ", ".join(parts),
			"%.1f / %.1f" % [_brightness(images[0], int(_camera.unproject_position(creature.global_position).x), int(_camera.unproject_position(creature.global_position).y), 8),
			_brightness(images[4], int(_camera.unproject_position(creature.global_position).x), int(_camera.unproject_position(creature.global_position).y), 8)]])
		_dismiss()


## Every body in the game with an older character.gdshader and with the present
## one, in one paused frame without fog or snow: must be the same pixels.
func _section_old(file: String) -> void:
	var old := Shader.new()
	old.code = FileAccess.get_file_as_string(file)
	await _enter(ZONES[0][0])
	for i: int in 3:
		_bring(i, _echo.global_position + _screen_right().rotated(Vector3.UP, 0.9 * i + 0.6) * 1.9)
	(_game.get_node("MarineSnow") as Node3D).visible = false
	(_game.get_node("Hud") as CanvasLayer).visible = false
	var darkness := _game.find_children("*", "WorldEnvironment", true, false)[0] as WorldEnvironment
	darkness.environment.volumetric_fog_enabled = false
	for step: String in ["dark", "pulse"]:
		if step == "pulse":
			await _pulse_here()
			await _wait(0.35)
		get_tree().paused = true
		var materials: Array[ShaderMaterial] = []
		# Only the bodies stay on screen: the floor, the haze and the marks
		# move with the shader clock even while the game is paused.
		var hidden: Array[GeometryInstance3D] = []
		for node: Node in _game.find_children("*", "GeometryInstance3D", true, false):
			var part := node as MeshInstance3D
			var known: int = materials.size()
			if part == null:
				hidden.append(node as GeometryInstance3D)
				continue
			var candidates: Array[Material] = [part.material_override]
			for surface: int in (part.mesh.get_surface_count() if part.mesh else 0):
				candidates.append(part.get_active_material(surface))
			for candidate: Material in candidates:
				var material := candidate as ShaderMaterial
				if material and material.shader == CharacterModel.BODY_SHADER:
					known = -1
					if not material in materials:
						materials.append(material)
			if known >= 0:
				hidden.append(part)
		for thing: GeometryInstance3D in hidden:
			# (its children may be bodies: only its own drawing goes)
			thing.layers = 0
		var images: Array[Image] = []
		for turn: int in 3:
			for material: ShaderMaterial in materials:
				material.shader = old if turn == 1 else CharacterModel.BODY_SHADER
			for frame: int in 30:
				await get_tree().process_frame
			images.append(await _raw())
		var lit: int = 0
		for y: int in range(0, SCREEN.y, 4):
			for x: int in range(0, SCREEN.x, 4):
				lit += 1 if images[0].get_pixel(x, y).get_luminance() > 0.01 else 0
		_note("old shader, %s: bodies cover about %d pixels" % [step, lit * 16])
		get_tree().paused = false
		for pair: Array in [["now / old", 1], ["now / now again", 2]]:
			var different: int = 0
			var most: float = 0.0
			var same: bool = images[0].get_data() == images[pair[1]].get_data()
			for y: int in (0 if same else SCREEN.y):
				for x: int in SCREEN.x:
					var a: Color = images[0].get_pixel(x, y)
					var b: Color = images[pair[1]].get_pixel(x, y)
					if a != b:
						different += 1
						most = maxf(most, maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b))))
			_note("old shader, %s, %s: %d materials, %d different pixels of %d, largest difference %.6f (linear)" % [
				step, pair[0], materials.size(), different, SCREEN.x * SCREEN.y, most])
	darkness.environment.volumetric_fog_enabled = true


# --- Cost ------------------------------------------------------------------------

func _section_skin_bench() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _enter(ZONES[1][0])
	var viewport: RID = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport, true)
	var eye := Camera3D.new()
	eye.fov = FOV
	eye.near = 0.02
	add_child(eye)
	_note("bench: %s, 1080p, vsync off, 6 rounds of 1 s per look, taking turns" % RenderingServer.get_video_adapter_name())
	for close: bool in [false, true]:
		if close:
			_aim(eye, _carried(_model(), "Head", SHOTS[0][2]), rad_to_deg(atan2(_echo.facing.x, _echo.facing.z)), 0.0, 0.24)
			eye.make_current()
		var frame_ms: Array[float] = [0.0, 0.0, 0.0, 0.0]
		var gpu_ms: Array[float] = [0.0, 0.0, 0.0, 0.0]
		var draws: Array[float] = [0.0, 0.0, 0.0, 0.0]
		for round_number: int in 7:
			for step: int in 4:
				var i: int = (step + round_number) % 4
				_model().set_skin_style(_styles[i])
				await get_tree().create_timer(0.3).timeout
				var started: int = Time.get_ticks_usec()
				var frames: int = 0
				var gpu: float = 0.0
				var drawn: float = 0.0
				while Time.get_ticks_usec() - started < 1000000:
					await get_tree().process_frame
					frames += 1
					gpu += RenderingServer.viewport_get_measured_render_time_gpu(viewport)
					drawn += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
				if round_number == 0:
					continue # warming up
				frame_ms[i] += (Time.get_ticks_usec() - started) / 1000.0 / frames / 6.0
				gpu_ms[i] += gpu / frames / 6.0
				draws[i] += drawn / frames / 6.0
		for i: int in 4:
			_note("bench %s %s: frame %.3f ms (%+.3f), GPU %.3f ms (%+.3f), draw calls %.0f" % ["close-up, head fills the picture" if close else "game camera",
				STYLE_NAMES[i], frame_ms[i], frame_ms[i] - frame_ms[0], gpu_ms[i], gpu_ms[i] - gpu_ms[0], draws[i]])
	_model().set_skin_style(null)


# --- Video -----------------------------------------------------------------------

## The four at once, each in a studio of its own, in step: a circle round her
## face, light wandering round her, swimming and turning.
func _section_video() -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 0)
	grid.add_theme_constant_override("v_separation", 0)
	add_child(grid)
	var views: Array[SubViewport] = []
	var lights: Array[Array] = []
	for i: int in 4:
		var holder := SubViewportContainer.new()
		var view: SubViewport = _make_studio(Vector2i(960, 540))
		holder.add_child(view)
		grid.add_child(holder)
		var label := Label.new()
		label.text = STYLE_NAMES[i]
		label.position = Vector2(20, 14)
		label.add_theme_font_size_override("font_size", 28)
		view.add_child(label)
		views.append(view)
		(view.get_node("Figure") as CharacterModel).set_skin_style(_styles[i])
		lights.append(view.find_children("Light*", "DirectionalLight3D", false, false))
	for frame: int in 30 * 22:
		var t: float = frame / 30.0
		for i: int in 4:
			var eye := views[i].get_node("Eye") as Camera3D
			var figure := views[i].get_node("Figure") as CharacterModel
			var sources: Array[DirectionalLight3D] = []
			sources.assign(lights[i])
			if t < 8.0:
				_light_studio(sources, SOFT)
				_aim(eye, _carried(figure, "Head", Vector3(0.0055, 0.825, 0.04)), sin(t / 8.0 * TAU) * 100.0, 5.0, 0.34)
			elif t < 14.0:
				_light_studio(sources, [[(t - 8.0) * 60.0 - 180.0, 22.0, 0.95]])
				_aim(eye, _carried(figure, "UpperChest", Vector3(0.0055, 0.76, 0.02)), 24.0, 6.0, 0.62)
			else:
				_light_studio(sources, SOFT)
				figure.preview_speed = 5.0
				figure.preview_facing = _from_angles([20.0, 150.0, -90.0, 20.0][mini(int((t - 14.0) / 2.0), 3)], 0.0)
				_aim(eye, Vector3(0.0, 0.95, 0.0), 15.0, 20.0, 2.0)
		await get_tree().process_frame


# --- Boards ----------------------------------------------------------------------

## A labelled board: one column per option and one row per [label, pictures];
## with a note the rows are the options and the columns consecutive frames.
func _board(board_name: String, rows: Array[Array], cell: Vector2, note: String = "") -> void:
	var viewport := SubViewport.new()
	viewport.disable_3d = true
	viewport.use_hdr_2d = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var stack := VBoxContainer.new()
	stack.theme = Game.ui_theme
	for row: Array in rows:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 6)
		var pictures: Array[Image] = row[1]
		for i: int in pictures.size():
			var box := VBoxContainer.new()
			var label := Label.new()
			label.text = "%s   %s" % [STYLE_NAMES[i], row[0]] if note == "" else ("%s   %s" % [row[0], note] if i == 0 else " ")
			label.add_theme_font_size_override("font_size", 20)
			label.add_theme_color_override("font_color", Color.WHITE)
			label.autowrap_mode = TextServer.AUTOWRAP_OFF
			box.custom_minimum_size.x = cell.x
			box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			var strip := Control.new()
			strip.custom_minimum_size = Vector2(cell.x, 30)
			strip.add_child(label)
			box.add_child(strip)
			var picture := TextureRect.new()
			picture.texture = ImageTexture.create_from_image(pictures[i])
			picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			picture.custom_minimum_size = cell
			picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			box.add_child(picture)
			line.add_child(box)
		stack.add_child(line)
	viewport.add_child(stack)
	add_child(viewport)
	await get_tree().process_frame
	viewport.size = Vector2i(stack.get_combined_minimum_size())
	for frame: int in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var sheet: Image = viewport.get_texture().get_image()
	sheet.convert(Image.FORMAT_RGB8)
	sheet.save_jpg(_folder.path_join("sheets/%s.jpg" % board_name), 0.9)
	viewport.queue_free()
	print("board ", board_name)
