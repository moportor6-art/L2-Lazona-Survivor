class_name SpriteLayer
extends Node3D
## Dibuja miles de sprites con un MultiMesh por (conjunto, animación).

const MAX_PER_BATCH := 2000
var _shader: Shader = preload("res://shaders/sprite.gdshader")
var _mesh: QuadMesh
var _batches: Dictionary = {}   # "id|modo" -> {mm, mmi, count}

func _ready() -> void:
	_mesh = QuadMesh.new()
	_mesh.size = Vector2(1, 1)

func _batch(set_: SpriteSet, mode: String) -> Dictionary:
	var key := set_.id + "|" + mode
	if _batches.has(key):
		return _batches[key]
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = _mesh
	mm.instance_count = MAX_PER_BATCH
	mm.visible_instance_count = 0
	var mat := ShaderMaterial.new()
	mat.shader = _shader
	mat.set_shader_parameter("atlas", set_.anims[mode]["tex"])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.custom_aabb = AABB(Vector3(-5000, -200, -5000), Vector3(10000, 400, 10000))
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	var b := {"mm": mm, "count": 0}
	_batches[key] = b
	return b

func begin_frame() -> void:
	for k in _batches:
		_batches[k]["count"] = 0

## t = tiempo de animación en segundos; once = no repetir (muerte); size_mult = escala extra.
func draw(set_: SpriteSet, mode: String, pos: Vector3, dir: int, t: float, once: bool = false, size_mult: float = 1.0) -> void:
	if not set_.anims.has(mode):
		return
	var n := set_.frames_in(mode)
	var fi := int(t * set_.fps_of(mode))
	fi = mini(fi, n - 1) if once else fi % n
	var f := set_.frame(mode, dir, fi)
	if f.is_empty():
		return
	var b := _batch(set_, mode)
	var i: int = b["count"]
	if i >= MAX_PER_BATCH:
		return
	var mm: MultiMesh = b["mm"]
	mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, pos))
	mm.set_instance_custom_data(i, Color(f[0], f[1], f[2], f[3]))
	mm.set_instance_color(i, Color(f[4] * size_mult, f[5] * size_mult, f[6] * size_mult, f[7] * size_mult))
	b["count"] = i + 1

func end_frame() -> void:
	for k in _batches:
		var b: Dictionary = _batches[k]
		(b["mm"] as MultiMesh).visible_instance_count = b["count"]
