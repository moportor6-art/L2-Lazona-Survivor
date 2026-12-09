class_name Save
extends RefCounted
## Guardado local (user://save.json): personaje y misiones desbloqueadas.

const PATH := "user://save.json"
static var data := {"level": 1, "xp": 0, "adena": 0, "missions_done": [], "best_time": {}}

static func load_game() -> void:
	if FileAccess.file_exists(PATH):
		var j = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if typeof(j) == TYPE_DICTIONARY:
			for k in j:
				data[k] = j[k]

static func save_game() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

static func xp_for_level(lv: int) -> int:
	return 10 + lv * 8 + lv * lv
