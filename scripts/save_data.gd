class_name SaveData
extends RefCounted
## The player's progress, written as a small JSON file in user:// after every
## completed stage (and when a new game starts or the mode changes).
## Worlds are stored by id ("ocean", "caves"...), see the Game autoload.

enum Mode { CALM, CHALLENGE }

## Bump when the format changes, so old files can be upgraded in from_dict.
## 2: skills became a SkillLoadout (version 1 only had an empty list).
const VERSION: int = 2
## write() writes here first and moves the file over the save only once it
## reads back, so a failed or cut-off write never replaces the last good save.
const TEMP_SUFFIX: String = ".tmp"

## World the players are in (or will start next).
var world_id: String = "ocean"
## Stage of that world to play next (0-based).
var stage_index: int = 0
var unlocked_worlds: PackedStringArray = PackedStringArray(["ocean"])
## Calm: both downed = restart the current level (and a bit more oxygen).
## Challenge: both downed = restart the current stage from level 1.
var mode: Mode = Mode.CALM
## The skills owned at the end of the last completed stage (picked between
## levels; cleared when a new world starts).
var skills: SkillLoadout = SkillLoadout.new("ocean")


func to_dict() -> Dictionary:
	return {
		"version": VERSION,
		"world": world_id,
		"stage": stage_index,
		"unlocked_worlds": Array(unlocked_worlds),
		"mode": "challenge" if mode == Mode.CHALLENGE else "calm",
		"skills": skills.to_dict(),
	}


static func from_dict(data: Dictionary) -> SaveData:
	var save := SaveData.new()
	save.world_id = str(data.get("world", save.world_id))
	# Never below the first stage (a broken or hand-edited file).
	save.stage_index = maxi(int(data.get("stage", 0)), 0)
	save.unlocked_worlds = _strings(data.get("unlocked_worlds", []))
	if not save.world_id in save.unlocked_worlds:
		save.unlocked_worlds.append(save.world_id)
	save.mode = Mode.CHALLENGE if str(data.get("mode", "calm")) == "challenge" else Mode.CALM
	# Version 1 saved an (always empty) list: start without skills.
	var saved_skills: Variant = data.get("skills", {})
	save.skills = SkillLoadout.from_dict(saved_skills as Dictionary) if saved_skills is Dictionary else SkillLoadout.new(save.world_id)
	if save.skills.world_id != save.world_id:
		save.skills = SkillLoadout.new(save.world_id)
	return save


## Writes the save; OK only when the file at path now holds it. Written to a
## temporary file, read back, then moved over the old save.
func write(path: String) -> Error:
	var temp_path: String = path + TEMP_SUFFIX
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var text: String = JSON.stringify(to_dict(), "\t")
	file.store_string(text)
	var error: Error = file.get_error()
	file.close()
	if error == OK and FileAccess.get_file_as_string(temp_path) != text:
		error = ERR_FILE_CORRUPT
	if error == OK:
		error = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp_path), ProjectSettings.globalize_path(path))
	if error != OK and FileAccess.file_exists(temp_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
	return error


## The save at path, or null if there is none or it cannot be read.
static func read(path: String) -> SaveData:
	if not FileAccess.file_exists(path):
		return null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		push_warning("SaveData: %s is not a valid save file" % path)
		return null
	return from_dict(parsed as Dictionary)


static func exists(path: String) -> bool:
	return FileAccess.file_exists(path)


static func _strings(value: Variant) -> PackedStringArray:
	var result := PackedStringArray()
	if value is Array:
		for item: Variant in value as Array:
			result.append(str(item))
	return result
