extends Node3D
## Giran en 3D (0.6). Se arma en tiempo de ejecución desde assets/giran (paquete giran.pck):
## layout.json (objetos del mapa 22_22 y NPCs reales de Giran) + meshes glTF reducidos.
## Los objetos repetidos se dibujan con MultiMesh por celdas para que el culling funcione en móvil.

signal start_mission(path: String)
signal open_menu

const DIR := "res://assets/giran/"
const CELL := 24.0
const Opts_ = preload("res://scripts/Opts.gd")

var ground_y := -34.0
var cam: Camera3D
var layer: SpriteLayer
var pset: SpriteSet
var pos := Vector3.ZERO
var pdir := 0
var ptime := 0.0
var moving := false
var speed := 6.0
var zoom := 8.5
var npcs: Array = []
var npc_nodes: Array = []
var boxes: Dictionary = {}     # celda -> [ [cx, cz, hx, hz, cosy, siny] ]
var joy_base := Vector2.ZERO
var joy_vec := Vector2.ZERO
var joy_id := -1
var touches := {}
var tap_start := {}
var walk_to := Vector3.INF
var walk_npc := -1
var hud: CanvasLayer
var root: Control
var lbl_info: Label
var lbl_hint: Label
var dialog: PanelContainer
var loading: Control
var load_bar: ProgressBar
var ready_city := false

static func available() -> bool:
	return FileAccess.file_exists(DIR + "layout.json")

func _ready() -> void:
	if OS.has_environment("L2_ZOOM"):
		zoom = float(OS.get_environment("L2_ZOOM"))
	_build_env()
	_build_hud()
	_load_city()

func _build_env() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.68, 0.84)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.78, 0.8, 0.88)
	e.ambient_light_energy = 0.9
	e.fog_enabled = true
	e.fog_light_color = Color(0.62, 0.72, 0.86)
	e.fog_density = 0.004
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, 35, 0)
	sun.light_energy = 0.9
	sun.shadow_enabled = false
	add_child(sun)
	layer = SpriteLayer.new()
	add_child(layer)
	cam = Camera3D.new()
	cam.fov = 38.0
	cam.far = 260.0
	add_child(cam)
	cam.make_current()

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = preload("res://scripts/L2Theme.gd").make()
	hud.add_child(root)
	lbl_info = Label.new()
	lbl_info.position = Vector2(20, 14)
	lbl_info.add_theme_font_size_override("font_size", 24)
	lbl_info.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl_info.add_theme_constant_override("outline_size", 6)
	root.add_child(lbl_info)
	lbl_hint = Label.new()
	lbl_hint.position = Vector2(300, 650)
	lbl_hint.size = Vector2(680, 40)
	lbl_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_hint.add_theme_font_size_override("font_size", 22)
	lbl_hint.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl_hint.add_theme_constant_override("outline_size", 6)
	lbl_hint.text = "Toca un NPC para hablar con él"
	root.add_child(lbl_hint)
	var mb := _btn("Menú", Vector2(1160, 12), Vector2(100, 56))
	mb.pressed.connect(func(): open_menu.emit())
	var zi := _btn("+", Vector2(1160, 80), Vector2(48, 48))
	zi.pressed.connect(func(): zoom = clampf(zoom - 2.0, 6.0, 26.0))
	var zo := _btn("-", Vector2(1212, 80), Vector2(48, 48))
	zo.pressed.connect(func(): zoom = clampf(zoom + 2.0, 6.0, 26.0))
	loading = ColorRect.new()
	(loading as ColorRect).color = Color(0.05, 0.06, 0.1)
	loading.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(loading)
	var lt := Label.new()
	lt.text = "Cargando Giran…"
	lt.add_theme_font_size_override("font_size", 36)
	lt.position = Vector2(500, 300)
	loading.add_child(lt)
	load_bar = ProgressBar.new()
	load_bar.position = Vector2(440, 360)
	load_bar.size = Vector2(400, 24)
	loading.add_child(load_bar)
	_refresh_info()

func _btn(t: String, p: Vector2, s: Vector2) -> Button:
	var b := Button.new()
	b.text = t
	b.position = p
	b.size = s
	b.add_theme_font_size_override("font_size", 24)
	root.add_child(b)
	return b

func _refresh_info() -> void:
	lbl_info.text = "Giran    Nv %d    EXP %d    Adena %d" % [Save.data["level"], Save.data["xp"], Save.data["adena"]]

# --- carga de la ciudad ---
func _load_city() -> void:
	var lay = JSON.parse_string(FileAccess.get_file_as_string(DIR + "layout.json"))
	ground_y = float(lay.get("ground", -34.0))
	pset = SpriteSet.load_set("res://assets/sprites/chars/l2fighter")
	_build_ground(lay)
	# agrupar por (mesh, celda)
	var groups: Dictionary = {}
	for it in lay["items"]:
		var key := "%s|%d|%d" % [it[0], int(floorf(it[1] / CELL)), int(floorf(it[3] / CELL))]
		if not groups.has(key):
			groups[key] = []
		groups[key].append(it)
	var meshes: Dictionary = {}
	var n := 0
	var total := groups.size()
	for key in groups:
		var items: Array = groups[key]
		var mk: String = items[0][0]
		if not meshes.has(mk):
			meshes[mk] = _get_mesh(mk)
		var m: Mesh = meshes[mk]
		if m != null:
			_add_group(mk, m, items)
		n += 1
		if n % 25 == 0:
			load_bar.value = 100.0 * n / total
			await get_tree().process_frame
	_spawn_npcs(lay.get("npcs", []))
	var sp := Vector3(824.0, ground_y, -1479.0)   # plaza frente al Gatekeeper
	for nd in npcs:
		if nd["role"] == "teleport":
			sp = Vector3(nd["x"] - 2.5, ground_y, nd["z"] + 2.5)
	pos = sp
	ready_city = true
	loading.queue_free()
	if OS.has_environment("L2_TALK"):   # solo pruebas
		for i in range(npcs.size()):
			if npcs[i]["role"] == OS.get_environment("L2_TALK"):
				pos = npcs[i]["pos"] + Vector3(3, 0, 3)
				_open_dialog(i)

func _build_ground(lay: Dictionary) -> void:
	var tex: Texture2D = null
	for f in DirAccess.get_files_at(DIR + "tex"):
		if f.begins_with("Giran_floor01_") and (f.ends_with(".jpg") or f.ends_with(".png")) and not f.ends_with(".import"):
			tex = load(DIR + "tex/" + f)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(1200, 1200)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.38, 0.5, 0.26)
	gm.roughness = 1.0
	g.material_override = gm
	g.position = Vector3(float(lay.get("centro", [820.0, -1480.0])[0]), ground_y - 0.06, float(lay.get("centro", [820.0, -1480.0])[1]))
	add_child(g)
	var c: Array = lay.get("centro", [820.0, -1480.0])
	var p := MeshInstance3D.new()
	var pm2 := PlaneMesh.new()
	pm2.size = Vector2(120, 120)
	p.mesh = pm2
	var m2 := StandardMaterial3D.new()
	if tex:
		m2.albedo_texture = tex
	m2.uv1_scale = Vector3(30, 30, 1)
	m2.albedo_color = Color(0.9, 0.88, 0.82)
	m2.roughness = 1.0
	p.material_override = m2
	p.position = Vector3(float(c[0]), ground_y - 0.03, float(c[1]))
	add_child(p)

func _get_mesh(key: String) -> Mesh:
	var path := DIR + "mesh/" + key + ".gltf"
	if not ResourceLoader.exists(path):
		return null
	var ps = load(path)
	if ps == null:
		return null
	var inst: Node = ps.instantiate()
	var mi := _find_mesh(inst)
	var out: Mesh = mi.mesh if mi else null
	inst.free()
	return out

func _find_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var r := _find_mesh(c)
		if r:
			return r
	return null

func _add_group(key: String, m: Mesh, items: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = items.size()
	var ab := m.get_aabb()
	var solid := not (key.contains("tree") or key.contains("grass") or key.contains("flower") or key.contains("leaf"))
	for i in range(items.size()):
		var it: Array = items[i]
		var basis := Basis.from_euler(Vector3(deg_to_rad(it[5]), deg_to_rad(it[4]), deg_to_rad(it[6])), EULER_ORDER_YXZ)
		basis = basis * Basis.from_scale(Vector3(it[7], it[8], it[9]))
		var t := Transform3D(basis, Vector3(it[1], it[2], it[3]))
		mm.set_instance_transform(i, t)
		if solid and ab.size.y * absf(it[8]) > 1.6 and ab.size.x * absf(it[7]) > 0.5 and ab.size.z * absf(it[9]) < 80.0:
			_add_box(t, ab, float(it[4]), Vector3(it[7], it[8], it[9]))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.visibility_range_end = 90.0
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)

func _add_box(t: Transform3D, ab: AABB, yaw_deg: float, sc: Vector3) -> void:
	var c := t * (ab.position + ab.size * 0.5)
	var hx := ab.size.x * absf(sc.x) * 0.5 * 0.9
	var hz := ab.size.z * absf(sc.z) * 0.5 * 0.9
	var y := deg_to_rad(yaw_deg)
	var b := [c.x, c.z, hx, hz, cos(y), sin(y)]
	var cell := Vector2i(int(floorf(c.x / 8.0)), int(floorf(c.z / 8.0)))
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var k := cell + Vector2i(dx, dz)
			if not boxes.has(k):
				boxes[k] = []
			boxes[k].append(b)

func _blocked(p: Vector3) -> bool:
	var cell := Vector2i(int(floorf(p.x / 8.0)), int(floorf(p.z / 8.0)))
	var l = boxes.get(cell)
	if l == null:
		return false
	for b in l:
		var dx: float = p.x - b[0]
		var dz: float = p.z - b[1]
		# al espacio local de la caja (rotación Y inversa)
		var lx: float = dx * b[4] - dz * b[5]
		var lz: float = dx * b[5] + dz * b[4]
		if absf(lx) < b[2] + 0.4 and absf(lz) < b[3] + 0.4:
			return true
	return false

# --- NPCs ---
func _spawn_npcs(list: Array) -> void:
	for n in list:
		var nd: Dictionary = n.duplicate()
		nd["pos"] = Vector3(float(n["x"]), ground_y, float(n["z"]))
		var lb := Label3D.new()
		lb.text = n["name"] + ("\n" + n["title"] if str(n.get("title", "")) != "" else "")
		lb.font_size = 40
		lb.pixel_size = 0.008
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.modulate = Color(1.0, 0.92, 0.55)
		lb.outline_size = 12
		lb.no_depth_test = true
		lb.position = nd["pos"] + Vector3(0, 2.7, 0)
		add_child(lb)
		npcs.append(nd)
		npc_nodes.append(lb)

func _npc_at_screen(p: Vector2) -> int:
	var best := -1
	var bd := 90.0
	for i in range(npcs.size()):
		var wp: Vector3 = npcs[i]["pos"] + Vector3(0, 1.0, 0)
		if cam.is_position_behind(wp):
			continue
		var d := cam.unproject_position(wp).distance_to(p)
		if d < bd:
			bd = d
			best = i
	return best

# --- entrada ---
func _input(ev: InputEvent) -> void:
	if not ready_city or dialog != null:
		return
	var vp := get_viewport().get_visible_rect().size
	if ev is InputEventScreenTouch:
		if ev.pressed:
			touches[ev.index] = ev.position
			tap_start[ev.index] = [ev.position, Time.get_ticks_msec()]
			if ev.position.x < vp.x * 0.5 and joy_id == -1 and ev.position.y > 100:
				joy_id = ev.index
				joy_base = ev.position
				joy_vec = Vector2.ZERO
		else:
			touches.erase(ev.index)
			var ts = tap_start.get(ev.index)
			tap_start.erase(ev.index)
			if ev.index == joy_id:
				joy_id = -1
				joy_vec = Vector2.ZERO
			if ts != null and (ev.position - ts[0]).length() < 14.0 and Time.get_ticks_msec() - ts[1] < 400:
				_tap(ev.position)
	elif ev is InputEventScreenDrag:
		touches[ev.index] = ev.position
		if ev.index == joy_id:
			joy_vec = ((ev.position - joy_base) / 90.0).limit_length(1.0)
			walk_to = Vector3.INF
			walk_npc = -1
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_tap(ev.position)
	elif ev is InputEventKey and ev.pressed and ev.keycode == KEY_E:
		_nearest_talk()

func _tap(p: Vector2) -> void:
	var i := _npc_at_screen(p)
	if i < 0:
		return
	walk_npc = i
	walk_to = npcs[i]["pos"]
	lbl_hint.text = "Yendo con %s…" % npcs[i]["name"]

func _nearest_talk() -> void:
	var bi := -1
	var bd := 5.0
	for i in range(npcs.size()):
		var d: float = npcs[i]["pos"].distance_to(pos)
		if d < bd:
			bd = d
			bi = i
	if bi >= 0:
		_open_dialog(bi)

func _process(dt: float) -> void:
	if not ready_city:
		return
	var v := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	if Input.is_key_pressed(KEY_A): v.x -= 1
	if Input.is_key_pressed(KEY_D): v.x += 1
	if Input.is_key_pressed(KEY_W): v.y -= 1
	if Input.is_key_pressed(KEY_S): v.y += 1
	v = (v + joy_vec).limit_length(1.0)
	if v.length() > 0.05:
		walk_to = Vector3.INF
		walk_npc = -1
	elif walk_to != Vector3.INF and dialog == null:
		var to := walk_to - pos
		to.y = 0.0
		if to.length() < 2.6:
			var i := walk_npc
			walk_to = Vector3.INF
			walk_npc = -1
			if i >= 0:
				_open_dialog(i)
		else:
			var d := to.normalized()
			v = Vector2(d.x, d.z)
	moving = v.length() > 0.05 and dialog == null
	if moving:
		var step := Vector3(v.x, 0, v.y) * speed * dt
		var np := pos + Vector3(step.x, 0, 0)
		if not _blocked(np):
			pos = np
		np = pos + Vector3(0, 0, step.z)
		if not _blocked(np):
			pos = np
		pdir = SpriteSet.dir_index(v.x, v.y)
		ptime += dt
	else:
		ptime += dt * 0.6
	# cámara
	var target := pos + Vector3(0, 0.8, 0)
	cam.position = target + Vector3(0, zoom * 0.85, zoom * 0.7)
	cam.look_at(target, Vector3.UP)
	# sprites
	layer.begin_frame()
	layer.draw(pset, "rn" if moving else "nu", pos, pdir, ptime, false, 1.2)
	for nd in npcs:
		var dd: Vector3 = pos - nd["pos"]
		layer.draw(pset, "nu", nd["pos"], SpriteSet.dir_index(dd.x, dd.z), ptime + float(int(nd["id"]) % 7) * 0.3, false, 1.2)
	layer.end_frame()
	if Opts_.get_opt("show_fps"):
		lbl_info.text = "Giran    Nv %d    EXP %d    Adena %d    FPS %d    dibujos %d" % [Save.data["level"], Save.data["xp"], Save.data["adena"], Engine.get_frames_per_second(), int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))]
	for i in range(npc_nodes.size()):
		npc_nodes[i].visible = npcs[i]["pos"].distance_to(pos) < 38.0

# --- diálogos ---
const ROLE_TEXT := {
	"teleport": ["Teletransportador", "Saludos, aventurero. Puedo enviarte a las zonas de caza que ya conoces. ¿A dónde quieres ir?"],
	"shop": ["Tienda de provisiones", "Pociones, pergaminos y provisiones para el camino. (Tienda disponible en la versión 0.8.)"],
	"shop_w": ["Armas", "Las mejores armas de Giran, de grado NG a S. (Tienda disponible en la versión 0.8.)"],
	"shop_a": ["Armaduras", "Armaduras y escudos para cada clase. (Tienda disponible en la versión 0.8.)"],
	"shop_m": ["Magia", "Libros de hechizos y varitas. (Tienda disponible en la versión 0.8.)"],
	"shop_j": ["Joyería", "Anillos, collares y pendientes. (Tienda disponible en la versión 0.8.)"],
	"smith": ["Herrero", "Puedo encantar tu equipo, si tienes pergaminos. (Encantamiento disponible en la versión 0.8.1.)"],
	"warehouse": ["Almacén", "Guarda aquí lo que no quieras cargar. (Almacén disponible en la versión 0.8.)"],
	"master": ["Maestro de clases", "Cuando estés listo, te guiaré en tu cambio de clase y te enseñaré nuevos skills. (Clases disponibles en la versión 0.9.)"],
	"olympiad": ["Olimpiada", "Cada semana, 20 raid bosses ponen a prueba a los héroes. (Olimpiada disponible en la versión 0.95.)"],
	"monument": ["Monumento de los Héroes", "Aquí se graban los nombres de los héroes. (Disponible en la versión 0.97.)"],
	"board": ["Gremio de aventureros", "Aquí aparecerán las misiones especiales y el mapa del mundo. (Versión 0.6.1 en adelante.)"],
	"buffer": ["Sacerdote", "Que la luz te acompañe. Los buffs de ciudad llegarán en la versión 0.8.2."],
}

func _open_dialog(i: int) -> void:
	var nd: Dictionary = npcs[i]
	var info: Array = ROLE_TEXT.get(nd["role"], ["", "..."])
	dialog = PanelContainer.new()
	dialog.position = Vector2(300, 190)
	dialog.custom_minimum_size = Vector2(680, 0)
	root.add_child(dialog)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	dialog.add_child(v)
	var t := Label.new()
	t.text = "%s  ·  %s" % [nd["name"], info[0]]
	t.add_theme_font_size_override("font_size", 30)
	t.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))
	v.add_child(t)
	var body := Label.new()
	body.text = info[1]
	body.autowrap_mode = TextServer.AUTOWRAP_WORD
	body.custom_minimum_size = Vector2(640, 0)
	body.add_theme_font_size_override("font_size", 24)
	v.add_child(body)
	if nd["role"] == "teleport":
		var done: Array = Save.data["missions_done"]
		var b := Button.new()
		b.text = "Ant Nest (Demo)  -  Queen Ant" + ("   [completada]" if done.has("ant_nest") else "")
		b.custom_minimum_size = Vector2(0, 64)
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(func():
			_close_dialog()
			start_mission.emit("res://data/missions/ant_nest.json"))
		v.add_child(b)
	var c := Button.new()
	c.text = "Cerrar"
	c.custom_minimum_size = Vector2(0, 52)
	c.add_theme_font_size_override("font_size", 22)
	c.pressed.connect(_close_dialog)
	v.add_child(c)
	lbl_hint.text = ""

func _close_dialog() -> void:
	if dialog:
		dialog.queue_free()
		dialog = null
	lbl_hint.text = "Toca un NPC para hablar con él"
	_refresh_info()
