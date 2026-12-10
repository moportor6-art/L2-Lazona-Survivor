extends RefCounted
## Ajustes de gráficos y sonido (portados del esquema del D2 Survivor). Se guardan en el save.
## Sin class_name a propósito: así se puede actualizar por paquete.

const DEFAULTS := {
	"master": 0.8, "sfx": 0.8, "music": 0.5, "muted": false,
	"quality": "alta", "auto_quality": true, "show_fps": true,
	"dmg_numbers": true, "cam_preset": 0, "fps_cap": 60, "shake": true, "hud_scale": 1.0, "minimap": true, "stress": false, "vibration": true, "colorblind": 0, "reduce_motion": false,
}
const PRESETS := {
	"baja":  {"max_enemies": 160, "dmg_labels": 12, "fx": false, "fps_cap": 30},
	"media": {"max_enemies": 240, "dmg_labels": 24, "fx": true, "fps_cap": 60},
	"alta":  {"max_enemies": 320, "dmg_labels": 36, "fx": true, "fps_cap": 60},
}
const ORDER := ["baja", "media", "alta"]

static func get_opt(k: String):
	var s: Dictionary = Save.data.get("settings", {})
	return s.get(k, DEFAULTS[k])

static func set_opt(k: String, v) -> void:
	if not Save.data.has("settings"):
		Save.data["settings"] = {}
	Save.data["settings"][k] = v
	Save.save_game()

static func preset() -> Dictionary:
	return PRESETS[get_opt("quality")]

## Sube o baja un escalón de calidad. Devuelve true si cambió.
static func step_quality(delta: int) -> bool:
	var i: int = ORDER.find(get_opt("quality")) + delta
	if i < 0 or i >= ORDER.size():
		return false
	set_opt("quality", ORDER[i])
	apply()
	return true

static func apply() -> void:
	var cap: int = int(get_opt("fps_cap"))
	# El límite lo decide solo el jugador (0 = sin límite). La calidad Baja sí fuerza 30.
	if get_opt("quality") == "baja":
		cap = 30 if cap == 0 else mini(cap, 30)
	Engine.max_fps = cap
	# Con más de 60 FPS la sincronía vertical no debe frenar el juego.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if (cap == 0 or cap > 60) else DisplayServer.VSYNC_ENABLED)
	var sfx = Engine.get_meta("sfx", null)
	if sfx:
		sfx.refresh_volumes()
