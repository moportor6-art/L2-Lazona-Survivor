extends Node
## Arranque. Vive solo en la APK (nunca va en los paquetes de actualización).
## Carga los paquetes .pck descargados por el actualizador y pasa a la escena principal.

const NATIVE := 1   # versión de la parte nativa (APK). Se sube cuando cambia el motor o los permisos.

func _ready() -> void:
	Engine.set_meta("native", NATIVE)
	var dir := "user://updates"
	var sp := dir + "/state.json"
	if FileAccess.file_exists(sp):
		var st = JSON.parse_string(FileAccess.get_file_as_string(sp))
		if typeof(st) == TYPE_DICTIONARY and int(st.get("native", 0)) == NATIVE:
			var packs: Array = st.get("packs", [])
			packs.sort_custom(func(a, b): return String(a) != "codigo.pck" and String(b) == "codigo.pck")   # el código va el último
			for p in packs:
				var f: String = dir + "/" + String(p)
				if FileAccess.file_exists(f):
					var ok := ProjectSettings.load_resource_pack(f, true)
					print("[boot] paquete ", f, " -> ", ok)
	get_tree().change_scene_to_file.call_deferred("res://scenes/Main.tscn")
