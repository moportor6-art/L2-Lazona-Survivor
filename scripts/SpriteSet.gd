class_name SpriteSet
extends RefCounted
## Conjunto de sprites de 8 direcciones (atlas WebP + sprite.json de tools/render).
## Índice de dirección: 0 = Sur (hacia la cámara), sentido horario: S, SO, O, NO, N, NE, E, SE.

const UNIT_PER_PX := 0.014  # 100 px del juego original = 1 unidad del mundo

var id: String
var scale: float = 1.0
var anims: Dictionary = {}   # modo -> {fps, n, frames, tex, size}
var px: float = 0.0          # unidades del mundo por píxel de atlas

static func load_set(dir: String) -> SpriteSet:
	var s := SpriteSet.new()
	var j = JSON.parse_string(FileAccess.get_file_as_string(dir + "/sprite.json"))
	s.id = j["id"]
	s.scale = float(j["scale"])
	s.px = 1.48 / s.scale * UNIT_PER_PX
	for mode in j["anims"]:
		var a: Dictionary = j["anims"][mode]
		var tex: Texture2D = load(dir + "/" + String(a["sheets"][0]).get_basename() + ".webp")
		s.anims[mode] = {"fps": float(a["fps"]), "n": int(a["n"]), "frames": a["frames"], "tex": tex}
	return s

## Devuelve [u0, v0, du, dv, offx, offy, w, h] para un frame, o una lista vacía.
func frame(mode: String, dir: int, idx: int) -> Array:
	var a: Dictionary = anims.get(mode, {})
	if a.is_empty():
		return []
	var f = a["frames"][dir][idx % int(a["n"])]
	if f == null:
		return []
	var tex: Texture2D = a["tex"]
	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	var sx: float = f[1]; var sy: float = f[2]; var sw: float = f[3]; var sh: float = f[4]
	# ox/oy vienen multiplicados por la escala del conjunto
	var ox: float = float(f[5]) / scale
	var oy: float = float(f[6]) / scale
	return [sx / tw, sy / th, sw / tw, sh / th, ox * px, oy * px, sw * px, sh * px]

func frames_in(mode: String) -> int:
	return int(anims[mode]["n"]) if anims.has(mode) else 0

func fps_of(mode: String) -> float:
	return float(anims[mode]["fps"]) if anims.has(mode) else 1.0

## Dirección (0-7) a partir de un vector de movimiento en el plano XZ (Z positivo = sur).
static func dir_index(dx: float, dz: float) -> int:
	if absf(dx) < 0.0001 and absf(dz) < 0.0001:
		return 0
	var a := atan2(dx, dz)
	return int(posmod(-roundi(a / (PI / 4.0)), 8))
