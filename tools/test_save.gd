extends SceneTree
## Headless save/load test: writes a SaveData to a test file, reads it back,
## checks defaults for old/broken files, and walks the Game progress through a
## whole world (3 completed stages -> next world unlocked), with the skills
## (saved with each stage, reset when the next world starts). Uses its own files
## in user://, so the real save is never touched.
##
## Run from the project folder:
##   godot --headless --path . -s res://tools/test_save.gd

const TEST_SAVE: String = "user://test_save.json"
const TEST_SETTINGS: String = "user://test_settings.json"
const WORLD_PATH: String = "res://worlds/ocean.tres"
## A path whose folder does not exist: every write to it fails.
const UNWRITABLE_SAVE: String = "user://qa_missing_folder/sub/save.json"

var _failures: int = 0


func _initialize() -> void:
	_test_round_trip()
	_test_defaults_and_broken_files()
	_test_world_progress()
	_test_failed_write()
	_test_bad_stage_index()
	for path: String in [TEST_SAVE, TEST_SETTINGS]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("RESULT: %s" % ("SAVE/LOAD OK" if _failures == 0 else "%d CHECKS FAILED" % _failures))
	quit(0 if _failures == 0 else 1)


func _test_round_trip() -> void:
	var save := SaveData.new()
	save.world_id = "caves"
	save.stage_index = 2
	save.unlocked_worlds = PackedStringArray(["ocean", "caves"])
	save.mode = SaveData.Mode.CHALLENGE
	save.skills = SkillLoadout.new("caves")
	save.skills.set_rank("echo", "lure_pulse", 1)
	save.skills.set_rank("guardian", "wide_swing", 2)
	_expect(save.write(TEST_SAVE) == OK, "write the save file")
	var loaded: SaveData = SaveData.read(TEST_SAVE)
	_expect(loaded != null, "read the save file back")
	if loaded == null:
		return
	_expect(loaded.world_id == "caves", "world survives the round trip")
	_expect(loaded.stage_index == 2, "stage survives the round trip")
	_expect(loaded.unlocked_worlds == PackedStringArray(["ocean", "caves"]), "unlocked worlds survive the round trip")
	_expect(loaded.mode == SaveData.Mode.CHALLENGE, "mode survives the round trip")
	_expect(loaded.skills.get_rank("echo", "lure_pulse") == 1, "an Echo skill survives the round trip")
	_expect(loaded.skills.get_rank("guardian", "wide_swing") == 2, "a Guardian skill and its rank survive the round trip")
	_expect(loaded.skills.get_rank("echo", "wide_swing") == 0, "skills stay with their character")
	_expect(loaded.skills.world_id == "caves", "the skills remember their world")
	print("  file content: " + FileAccess.get_file_as_string(TEST_SAVE).replace("\n", " ").replace("\t", ""))


func _test_defaults_and_broken_files() -> void:
	var partial: SaveData = SaveData.from_dict({"world": "ocean"})
	_expect(partial.stage_index == 0 and partial.mode == SaveData.Mode.CALM and partial.skills.is_empty(), "missing fields get defaults")
	_expect("ocean" in partial.unlocked_worlds, "the current world is always unlocked")
	var old_format: SaveData = SaveData.from_dict({"version": 1, "world": "ocean", "skills": []})
	_expect(old_format.skills != null and old_format.skills.is_empty(), "a version 1 save (skills list) loads without skills")
	var other_world: SaveData = SaveData.from_dict({"world": "caves", "skills": {"world": "ocean", "echo": {"far_echo": 2}}})
	_expect(other_world.skills.is_empty() and other_world.skills.world_id == "caves", "skills of another world are dropped")
	var file := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string("{ not json")
	file.close()
	_expect(SaveData.read(TEST_SAVE) == null, "a broken file reads as no save")
	_expect(SaveData.read("user://does_not_exist.json") == null, "a missing file reads as no save")


func _test_world_progress() -> void:
	var game := GameState.new()
	game.save_path = TEST_SAVE
	game.settings_path = TEST_SETTINGS
	var worlds: Array[WorldConfig] = [load(WORLD_PATH) as WorldConfig]
	game.worlds = worlds
	game.preferred_mode = SaveData.Mode.CALM
	game.save = game._fresh_save()
	_expect(game.get_current_world() != null, "the Ocean config is found by id")

	var skills := SkillLoadout.new("ocean")
	skills.set_rank("echo", "far_echo", 1)
	skills.set_rank("guardian", "dash", 1)
	_expect(not game.complete_stage(skills), "stage 1 done: the world goes on")
	_expect(game.save.world_id == "ocean" and game.save.stage_index == 1, "saved at Ocean stage 2")
	_expect(game.journey_step_from == Vector2i(0, 0), "the Journey will light the Ocean up from stage 1")
	_expect(game.save.skills.get_rank("echo", "far_echo") == 1 and game.save.skills.get_rank("guardian", "dash") == 1, "the stage's skills are saved")
	skills.set_rank("echo", "far_echo", 2)
	_expect(game.save.skills.get_rank("echo", "far_echo") == 1, "the save keeps its own copy of the skills")
	var reloaded: SaveData = SaveData.read(TEST_SAVE)
	_expect(reloaded != null and reloaded.skills.get_rank("guardian", "dash") == 1, "the skills were written to disk")
	_expect(not game.complete_stage(), "stage 2 done: the world goes on")
	_expect(game.complete_stage(skills), "stage 3 done: the world is finished")
	_expect(game.save.skills.is_empty() and game.save.skills.world_id == "caves", "a new world starts without skills")
	_expect(game.finished_world_id == "ocean", "story screen will be the Ocean's")
	_expect(game.story_id == "ocean_end" and game.journey_step_from == Vector2i(0, 2), "its ending story, then the Journey steps on from Ocean stage 3")
	_expect(game.get_story_path_for("intro").ends_with("intro_en.txt") and FileAccess.file_exists(game.get_story_path_for("intro")),
		"the intro story exists")
	_expect(game.save.world_id == "caves" and game.save.stage_index == 0, "moved to Caves stage 1")
	_expect(game.is_world_unlocked("caves") and not game.is_world_unlocked("forest"), "Caves unlocked, Forest still locked")
	_expect(game.is_world_completed("ocean") and not game.is_world_completed("caves"), "Ocean completed, Caves not")
	_expect(game.get_completed_world_count() == 1, "one world restored on the Journey")

	var loaded: SaveData = SaveData.read(TEST_SAVE)
	_expect(loaded != null and loaded.world_id == "caves" and "caves" in loaded.unlocked_worlds, "the progress was written to disk")
	game.toggle_mode()
	var after_toggle: SaveData = SaveData.read(TEST_SAVE)
	_expect(after_toggle != null and after_toggle.mode == SaveData.Mode.CHALLENGE, "changing the mode updates the save")

	game.set_brightness(1.2)
	game.brightness = game.default_brightness
	game._load_settings()
	_expect(is_equal_approx(game.brightness, 1.2), "the brightness setting is saved and loaded")
	game.set_brightness(99.0)
	_expect(is_equal_approx(game.brightness, game.max_brightness), "the brightness is clamped to its range")
	var old_settings := FileAccess.open(game.settings_path, FileAccess.WRITE)
	old_settings.store_string(JSON.stringify({"version": 2, "language": "en", "brightness": 0.7}))
	old_settings.close()
	game._load_settings()
	_expect(is_equal_approx(game.brightness, 1.0), "a version 2 settings file's 70 %% brightness becomes the new 100 %% (got %.2f)" % game.brightness)
	old_settings = FileAccess.open(game.settings_path, FileAccess.WRITE)
	old_settings.store_string(JSON.stringify({"language": "en", "brightness": 0.7}))
	old_settings.close()
	game._load_settings()
	_expect(is_equal_approx(game.brightness, game.max_brightness), "a version 1 file's 70 %% (today's 49 %%) is clamped to the range (got %.2f)" % game.brightness)
	game.set_volume("Music", 0.35)
	game.volumes["Music"] = game.default_volume
	game._load_settings()
	_expect(is_equal_approx(game.get_volume("Music"), 0.35), "a bus volume is saved and loaded")
	game.set_volume("SFX", 7.0)
	_expect(is_equal_approx(game.get_volume("SFX"), 1.0), "a bus volume is clamped to 0-1")
	game.free()


## QA Q01: a failed write is reported (the stage summary must not claim
## "Progress saved"); a good write replaces the old file in one step.
func _test_failed_write() -> void:
	var save := SaveData.new()
	_expect(save.write(UNWRITABLE_SAVE) != OK and not FileAccess.file_exists(UNWRITABLE_SAVE),
		"writing into a missing folder fails and leaves no file")
	save.stage_index = 1
	_expect(save.write(TEST_SAVE) == OK, "a save is written")
	save.stage_index = 2
	_expect(save.write(TEST_SAVE) == OK, "and written again over the old file")
	var again: SaveData = SaveData.read(TEST_SAVE)
	_expect(again != null and again.stage_index == 2, "the second write replaced the first")
	_expect(not FileAccess.file_exists(TEST_SAVE + SaveData.TEMP_SUFFIX), "no temporary file is left behind")

	var game := GameState.new()
	game.save_path = UNWRITABLE_SAVE
	game.settings_path = TEST_SETTINGS
	var worlds: Array[WorldConfig] = [load(WORLD_PATH) as WorldConfig]
	game.worlds = worlds
	game.save = game._fresh_save()
	game.complete_stage()
	_expect(not game.last_save_written, "Game knows the stage's save could not be written")
	_expect(game.save.stage_index == 1, "the progress is still kept in memory")
	game.save_path = TEST_SAVE
	_expect(game.write_save() and game.last_save_written, "writing again to a good path succeeds and says so")
	game.free()


## QA Q06: a save with a negative stage (hand-edited or broken) starts at
## stage 1 instead of playing "stage 0" twice.
func _test_bad_stage_index() -> void:
	var negative: SaveData = SaveData.from_dict({"world": "ocean", "stage": -1})
	_expect(negative.stage_index == 0, "a negative stage index is read as the first stage (got %d)" % negative.stage_index)
	var game := GameState.new()
	game.save_path = TEST_SAVE
	game.settings_path = TEST_SETTINGS
	var worlds: Array[WorldConfig] = [load(WORLD_PATH) as WorldConfig]
	game.worlds = worlds
	game.save = negative
	game.complete_stage()
	_expect(game.save.stage_index == 1, "completing it moves on to stage 2 (got %d)" % game.save.stage_index)
	game.free()


func _expect(condition: bool, description: String) -> void:
	print("  %s %s" % ["ok  " if condition else "FAIL", description])
	if not condition:
		_failures += 1
