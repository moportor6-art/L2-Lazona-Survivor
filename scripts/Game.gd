class_name Game
extends Node3D
## Misión survivor: el Fighter contra hordas de monstruos reales de la zona y un raid boss al final.

signal exit_to_hub

var mission_path := ""
var mission: Dictionary = {}

# --- nodos ---
var layer: SpriteLayer
var cam: Camera3D
var hud: CanvasLayer
var lbl_time: Label
var lbl_info: Label
var lbl_msg: Label
var bar_hp: TextureProgressBar
var bar_xp: TextureProgressBar
var bar_boss: TextureProgressBar
var bar_tgt: TextureProgressBar
var lbl_tgt: Label
var tgt_tick := 0
var overlay: Control
var lbl_hp: Label
var lbl_lv: Label
var lbl_boss: Label
var joy_base := Vector2.ZERO
var joy_vec := Vector2.ZERO
var joy_id := -1
var touches := {}
var pinch_last := 0.0
var proj_mm: MultiMesh

# --- sprites ---
var sets: Dictionary = {}

# --- estado ---
var t_run := 0.0
var player_pos := Vector3.ZERO
var player_dir := 0
var player_t := 0.0
var attack_anim := 0.0
var hp := 150.0
var max_hp := 150.0
var level := 1
var xp := 0
var xp_total := 0
var kills := 0
var speed := 5.0
var dmg_mult := 1.0
var area_mult := 1.0
var cd_mult := 1.0
var regen := 0.0
var w_strike := 1
var w_blade := 1
var w_aura := 0
var w_stun := 0
var cd_stun := 3.0
var cb_rect: ColorRect
var mp := 80.0
var max_mp := 80.0
var mp_regen := 7.0
var cp := 40.0
var max_cp := 40.0
var cp_idle := 0.0
var bdmg := 1.0
var bspd := 1.0
var buffs: Array = []
var kill_streak := 0
var bar_mp: TextureProgressBar
var bar_cp: TextureProgressBar
var buff_box: Control
var cd_strike := 0.0
var cd_blade := 0.35
var cd_aura := 0.0
var hurt_cd := 0.0
var enemies: Array = []
var projectiles: Array = []
var effects: Array = []
var dmg_labels: Array = []
const Opts_ := preload("res://scripts/Opts.gd")
const CAM_PRESETS := [["Normal", 10.0, 50.0], ["Cerca", 7.0, 50.0], ["Lejos", 16.0, 50.0], ["Inclinada", 11.0, 36.0], ["Cenital", 14.0, 70.0]]
var tune_t := 0.0
var tune_bad := 0.0
var boss: Dictionary = {}
var boss_spawned := false
var spawn_acc := 0.0
var paused_ui := false
var finished := false
var cast_t := -1.0
var autosave_t := 0.0
var cam_zoom := 10.0
var cam_pitch := 50.0

func _ready() -> void:
	mission = JSON.parse_string(FileAccess.get_file_as_string(mission_path))
	if OS.has_environment("L2_MENU"):   # solo pruebas: abre el menú de mejoras
		get_tree().create_timer(2.0).timeout.connect(_level_up_menu)
	if OS.has_environment("L2_STUN"):
		w_stun = 2
	if OS.has_environment("L2_CB"):
		Opts_.set_opt("colorblind", int(OS.get_environment("L2_CB")))
	_build_world()
	_build_hud()
	_apply_cam(int(Opts_.get_opt("cam_preset")), false)
	for id in ["chars/l2fighter", "monsters/queen_ant", "monsters/ant", "monsters/ant_soldier", "monsters/ant_larva"]:
		var s := SpriteSet.load_set("res://assets/sprites/" + id)
		sets[s.id] = s

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.05, 0.07, 0.06)
	env.environment = e
	add_child(env)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(4000, 4000)
	ground.mesh = pm
	var gm := ShaderMaterial.new()
	gm.shader = load("res://shaders/ground.gdshader")
	ground.material_override = gm
	add_child(ground)
	layer = SpriteLayer.new()
	add_child(layer)
	cam = Camera3D.new()
	cam.fov = 38.0
	cam.far = 400.0
	add_child(cam)
	cam.make_current()
	# proyectiles
	var sm := SphereMesh.new()
	sm.radius = 0.16
	sm.height = 0.32
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.85, 0.3)
	sm.material = mat
	proj_mm = MultiMesh.new()
	proj_mm.transform_format = MultiMesh.TRANSFORM_3D
	proj_mm.mesh = sm
	proj_mm.instance_count = 200
	proj_mm.visible_instance_count = 0
	var pmi := MultiMeshInstance3D.new()
	pmi.multimesh = proj_mm
	pmi.custom_aabb = AABB(Vector3(-1000, -50, -1000), Vector3(2000, 100, 2000))
	add_child(pmi)

func _build_hud() -> void:
	var cbl := CanvasLayer.new()
	cbl.layer = 0
	add_child(cbl)
	_build_colorblind(cbl)
	hud = CanvasLayer.new()
	add_child(hud)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = preload("res://scripts/L2Theme.gd").make()
	hud.add_child(root)
	var hl := Control.new()
	hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hl.scale = Vector2.ONE * float(Opts_.get_opt("hud_scale"))
	root.add_child(hl)
	bar_hp = _bar(hl, Vector2(20, 16), Vector2(360, 26), "hp")
	bar_xp = _bar(hl, Vector2(20, 48), Vector2(360, 14), "exp")
	lbl_hp = _label(hl, Vector2(28, 14), 18)
	var badge := TextureRect.new()
	badge.texture = load("res://assets/ui/ps_levelback.png")
	badge.position = Vector2(388, 14)
	badge.size = Vector2(48, 48)
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode = TextureRect.STRETCH_SCALE
	hl.add_child(badge)
	lbl_lv = _label(hl, Vector2(388, 24), 22)
	lbl_lv.size = Vector2(48, 28)
	lbl_lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_boss = _label(root, Vector2(340, 632), 22)
	lbl_boss.size = Vector2(600, 28)
	lbl_boss.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_time = _label(root, Vector2(560, 10), 34)
	bar_mp = _bar(hl, Vector2(20, 64), Vector2(360, 12), "mp")
	bar_cp = _bar(hl, Vector2(20, 78), Vector2(360, 10), "cp")
	lbl_info = _label(hl, Vector2(20, 90), 20)
	buff_box = Control.new()
	buff_box.position = Vector2(20, 124)
	buff_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hl.add_child(buff_box)
	lbl_msg = _label(root, Vector2(380, 300), 30)
	lbl_msg.size = Vector2(520, 60)
	lbl_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bar_boss = _bar(root, Vector2(340, 664), Vector2(600, 24), "cp")
	bar_boss.visible = false
	bar_tgt = _bar(root, Vector2(470, 62), Vector2(340, 14), "cp")
	bar_tgt.visible = false
	lbl_tgt = _label(root, Vector2(470, 76), 18)
	lbl_tgt.size = Vector2(340, 22)
	lbl_tgt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var salir := _button(root, "Salir", Vector2(1160, 12), Vector2(100, 56))
	salir.pressed.connect(_on_salir)
	var zin := _button(root, "+", Vector2(1160, 80), Vector2(48, 48))
	zin.pressed.connect(func(): cam_zoom = clampf(cam_zoom - 2.0, 6.0, 26.0))
	var zout := _button(root, "-", Vector2(1212, 80), Vector2(48, 48))
	zout.pressed.connect(func(): cam_zoom = clampf(cam_zoom + 2.0, 6.0, 26.0))
	var tilt := _button(root, "Cámara", Vector2(1160, 134), Vector2(100, 44))
	tilt.pressed.connect(func():
		var i := (int(Opts_.get_opt("cam_preset")) + 1) % CAM_PRESETS.size()
		Opts_.set_opt("cam_preset", i)
		_apply_cam(i, true))
	_build_skillbar(root)
	_build_minimap(root)
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	overlay.theme = preload("res://scripts/L2Theme.gd").make()
	hud.add_child(overlay)

func _bar(parent: Control, pos: Vector2, sz: Vector2, kind: String) -> TextureProgressBar:
	# Barras con las texturas originales de L2UI_CH3 (ps_hpbar, ps_expbar, ps_cpbar...).
	var b := TextureProgressBar.new()
	b.position = pos
	b.size = sz
	b.nine_patch_stretch = true
	b.texture_under = load("res://assets/ui/ps_%sbar_back.png" % kind)
	b.texture_progress = load("res://assets/ui/ps_%sbar.png" % kind)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(b)
	return b

var skill_slots: Array = []

func _build_skillbar(root: Control) -> void:
	# Barra de skills con iconos originales (Power Strike, Mortal Blow, Aura of Hate) y espera visible.
	var defs := [["skill0003", "w_strike"], ["skill0016", "w_blade"], ["skill0018", "w_aura"], ["skill0100", "w_stun"]]
	for i in defs.size():
		var slot := Control.new()
		slot.position = Vector2(540 + i * 64, 640)
		slot.size = Vector2(56, 56)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(slot)
		var back := TextureRect.new()
		back.texture = load("res://assets/ui/AbnormalBack.png")
		back.size = Vector2(56, 56)
		back.stretch_mode = TextureRect.STRETCH_SCALE
		slot.add_child(back)
		var ic := TextureRect.new()
		ic.texture = load("res://assets/ui/icons/%s.png" % defs[i][0])
		ic.position = Vector2(8, 8)
		ic.size = Vector2(40, 40)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_SCALE
		slot.add_child(ic)
		var cd := ColorRect.new()
		cd.color = Color(0, 0, 0, 0.6)
		cd.position = Vector2(8, 8)
		cd.size = Vector2(40, 0)
		slot.add_child(cd)
		var fr := ReferenceRect.new()
		fr.border_color = Color(0.62, 0.5, 0.28)
		fr.border_width = 2.0
		fr.editor_only = false
		fr.size = Vector2(56, 56)
		slot.add_child(fr)
		var lv := _label(slot, Vector2(34, 32), 18)
		skill_slots.append({"icon": ic, "cd": cd, "lv": lv, "var": defs[i][1]})

func _update_skillbar() -> void:
	var cds := {"w_strike": [cd_strike, 1.3 * cd_mult], "w_blade": [cd_blade, 0.55 * cd_mult], "w_aura": [cd_aura, 0.5], "w_stun": [cd_stun, 6.0 * cd_mult]}
	for s in skill_slots:
		var lvl: int = int(get(s["var"]))
		(s["icon"] as TextureRect).modulate = Color(1, 1, 1, 1) if lvl > 0 else Color(0.35, 0.35, 0.35, 1)
		(s["lv"] as Label).text = str(lvl) if lvl > 0 else ""
		var c: Array = cds[s["var"]]
		var frac := clampf(float(c[0]) / maxf(0.01, float(c[1])), 0.0, 1.0) if lvl > 0 else 0.0
		(s["cd"] as ColorRect).size.y = 40.0 * frac

func _label(parent: Control, pos: Vector2, size_px: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func _button(parent: Control, text: String, pos: Vector2, sz: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = sz
	b.add_theme_font_size_override("font_size", 22)
	parent.add_child(b)
	return b

# ---------------------------------------------------------------- entrada
func _input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		var vp := get_viewport().get_visible_rect().size
		if ev.pressed:
			touches[ev.index] = ev.position
			if ev.position.x < vp.x * 0.5 and joy_id == -1 and ev.position.y > 100:
				joy_id = ev.index
				joy_base = ev.position
				joy_vec = Vector2.ZERO
		else:
			touches.erase(ev.index)
			if ev.index == joy_id:
				joy_id = -1
				joy_vec = Vector2.ZERO
			pinch_last = 0.0
	elif ev is InputEventScreenDrag:
		touches[ev.index] = ev.position
		if ev.index == joy_id:
			joy_vec = ((ev.position - joy_base) / 90.0).limit_length(1.0)
		if touches.size() == 2:
			var ks := touches.keys()
			var d: float = (touches[ks[0]] - touches[ks[1]]).length()
			if pinch_last > 0.0:
				cam_zoom = clampf(cam_zoom - (d - pinch_last) * 0.02, 6.0, 26.0)
			pinch_last = d
	elif ev is InputEventMouseButton and ev.pressed:
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam_zoom = clampf(cam_zoom - 1.0, 6.0, 26.0)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam_zoom = clampf(cam_zoom + 1.0, 6.0, 26.0)

func _move_input() -> Vector2:
	var v := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	if Input.is_key_pressed(KEY_A): v.x -= 1
	if Input.is_key_pressed(KEY_D): v.x += 1
	if Input.is_key_pressed(KEY_W): v.y -= 1
	if Input.is_key_pressed(KEY_S): v.y += 1
	v = (v + joy_vec).limit_length(1.0)
	return v

# ---------------------------------------------------------------- bucle
func _process(dt: float) -> void:
	if sets.is_empty():
		return
	if not (paused_ui or finished):
		_update(dt)
	_draw_all(dt)
	_update_hud()

func _apply_cam(i: int, announce: bool) -> void:
	var c: Array = CAM_PRESETS[i]
	cam_zoom = c[1]
	cam_pitch = c[2]
	if announce:
		lbl_msg.text = "Cámara: %s" % c[0]
		get_tree().create_timer(1.5).timeout.connect(func(): lbl_msg.text = "")

func _auto_tune(dt: float) -> void:
	if not Opts_.get_opt("auto_quality") or OS.has_environment("L2_NOTUNE"):
		return
	var hz := maxf(60.0, DisplayServer.screen_get_refresh_rate())
	var target := (float(Engine.max_fps) if Engine.max_fps > 0 else hz) * 0.7
	if t_run > 5.0 and float(Engine.get_frames_per_second()) < target:
		tune_bad += dt
	else:
		tune_bad = maxf(0.0, tune_bad - dt)
	if tune_bad > 4.0:
		tune_bad = 0.0
		if Opts_.step_quality(-1):
			lbl_msg.text = "Rendimiento bajo: calidad %s" % Opts_.get_opt("quality")
			get_tree().create_timer(3.0).timeout.connect(func(): lbl_msg.text = "")

func _update(dt: float) -> void:
	_auto_tune(dt)
	t_run += dt
	player_t += dt
	attack_anim = maxf(0.0, attack_anim - dt)
	hurt_cd = maxf(0.0, hurt_cd - dt)
	if cast_t >= 0.0:
		cast_t -= dt
		if cast_t < 0.0:
			_leave(false)
			return
	var mv := _move_input()
	if OS.has_environment("L2_AUTO"):
		mv = Vector2(cos(t_run * 0.5), sin(t_run * 0.5))
	if mv.length() > 0.05:
		player_pos += Vector3(mv.x, 0, mv.y) * speed * bspd * dt
		player_dir = SpriteSet.dir_index(mv.x, mv.y)
		player_dir_angle = atan2(mv.x, mv.y)
	hp = minf(max_hp, hp + regen * dt)
	_spawn(dt)
	_tick_buffs(dt)
	_stress_tick(dt)
	_weapons(dt)
	_enemies(dt)
	_projectiles(dt)
	autosave_t += dt
	if autosave_t >= 60.0:
		autosave_t = 0.0
		Save.save_game()
	if t_run >= mission["duration"] and not boss_spawned:
		_spawn_boss()
	if hp <= 0.0:
		_finish(false)

func _spawn(dt: float) -> void:
	var wave: Dictionary = mission["waves"][0]
	for w in mission["waves"]:
		if t_run >= w["from"]:
			wave = w
	if t_run >= mission["boss"]["time"] and not boss_spawned:
		_spawn_boss()
	spawn_acc += dt * wave["rate"] * (1.0 + level * 0.06)
	while spawn_acc >= 1.0:
		spawn_acc -= 1.0
		if enemies.size() < int(Opts_.preset()["max_enemies"]):
			_add_enemy(_pick(wave["mix"]), 15.0 + randf() * 5.0)

func _pick(mix: Dictionary) -> String:
	var r := randf()
	var acc := 0.0
	for k in mix:
		acc += mix[k]
		if r <= acc:
			return k
	return mix.keys()[0]

func _add_enemy(type: String, dist: float, around: Vector3 = Vector3.INF) -> void:
	var def: Dictionary = mission["enemies"][type]
	var c := player_pos if around == Vector3.INF else around
	var a := randf() * TAU
	var scale_hp := 1.0 + t_run / 130.0
	enemies.append({"type": type, "pos": c + Vector3(cos(a), 0, sin(a)) * dist, "hp": def["hp"] * scale_hp,
		"mhp": def["hp"] * scale_hp, "dir": 0, "t": randf() * 2.0, "dead": -1.0, "atk": 0.0, "size": def["size"], "def": def})

func _spawn_boss() -> void:
	boss_spawned = true
	_log("¡Aparece %s!" % mission["boss"].get("name", "el jefe"))
	Engine.get_meta("sfx").music("jefe")
	var b: Dictionary = mission["boss"]
	boss = {"type": "queen_ant", "pos": player_pos + Vector3(0, 0, -12), "hp": b["hp"], "max": b["hp"], "dir": 0,
		"t": 0.0, "dead": -1.0, "atk": 0.0, "size": b["size"], "summon": b["summon_every"], "def": b}
	lbl_msg.text = "¡%s ha despertado!" % b["name"]
	get_tree().create_timer(3.0).timeout.connect(func(): lbl_msg.text = "")

# --- armas ---
func _weapons(dt: float) -> void:
	cd_strike -= dt
	cd_blade -= dt
	cd_aura -= dt
	cd_stun -= dt
	if w_strike > 0 and cd_strike <= 0.0 and mp >= 6.0:
		mp -= 6.0
		cd_strike = 1.3 * cd_mult
		var r := (2.2 + 0.25 * w_strike) * area_mult
		var d := (28.0 + 9.0 * w_strike) * dmg_mult * bdmg
		var hit := false
		for e in enemies:
			if e["dead"] < 0.0 and e["pos"].distance_to(player_pos) <= r:
				_hurt(e, d)
				var kb: Vector3 = (e["pos"] - player_pos)
				kb.y = 0.0
				e["pos"] += kb.normalized() * 0.9
				hit = true
		if not boss.is_empty() and boss["dead"] < 0.0 and boss["pos"].distance_to(player_pos) <= r + 1.2:
			_hurt(boss, d)
			hit = true
		attack_anim = 0.5
		var tg := _nearest()
		var ang := player_dir_angle
		if tg != Vector3.INF:
			ang = atan2(tg.x - player_pos.x, tg.z - player_pos.z)
		Engine.get_meta("sfx").play_any(["sword_small_1", "sword_small_2", "sword_small_3"], 0.06)
		if not Opts_.get_opt("reduce_motion"):
			_slash(player_pos, ang, r, Color(1.0, 0.85, 0.45, 0.9))
	if w_stun > 0 and cd_stun <= 0.0 and mp >= 10.0:
		mp -= 10.0
		cd_stun = 6.0 * cd_mult
		var rs := (3.4 + 0.3 * w_stun) * area_mult
		for e in enemies:
			if e["dead"] < 0.0 and e["pos"].distance_to(player_pos) <= rs:
				_hurt(e, (14.0 + 6.0 * w_stun) * dmg_mult * bdmg)
				e["stun"] = 1.2 + 0.2 * w_stun
		if not boss.is_empty() and boss["dead"] < 0.0 and boss["pos"].distance_to(player_pos) <= rs + 1.2:
			_hurt(boss, (14.0 + 6.0 * w_stun) * dmg_mult * bdmg)
		_ring(player_pos, rs, Color(1.0, 0.55, 0.15, 0.45))
		Engine.get_meta("sfx").play("quest_itemget", 0.6)
		_log("Golpe aturdidor: enemigos aturdidos")
	if w_blade > 0 and cd_blade <= 0.0 and mp >= 2.0:
		cd_blade = 0.55 * cd_mult
		var tgt := _nearest()
		if tgt != Vector3.INF:
			mp -= 2.0
			for i in range(w_blade):
				var spread := (i - (w_blade - 1) * 0.5) * 0.18
				var fire := func():
					var t2 := _nearest()
					if t2 == Vector3.INF:
						t2 = tgt
					var dir := (t2 - player_pos).normalized().rotated(Vector3.UP, spread)
					projectiles.append({"pos": player_pos + Vector3(0, 0.6, 0), "vel": dir * 14.0, "life": 1.4, "dmg": 11.0 * dmg_mult * bdmg})
					Engine.get_meta("sfx").play_any(["dagger_1", "dagger_2", "dagger_3"], 0.05)
				if i == 0:
					fire.call()
				else:
					get_tree().create_timer(0.09 * i).timeout.connect(fire)
	if w_aura > 0 and cd_aura <= 0.0:
		cd_aura = 0.5
		var r2 := (1.8 + 0.3 * w_aura) * area_mult
		for e in enemies:
			if e["dead"] < 0.0 and e["pos"].distance_to(player_pos) <= r2:
				_hurt(e, 4.0 * w_aura * dmg_mult * bdmg)
		_ring(player_pos, r2, Color(0.4, 0.6, 1.0, 0.3))

func _nearest() -> Vector3:
	var best := Vector3.INF
	var bd := 1e9
	for e in enemies:
		if e["dead"] < 0.0:
			var d: float = e["pos"].distance_squared_to(player_pos)
			if d < bd:
				bd = d
				best = e["pos"]
	if not boss.is_empty() and boss["dead"] < 0.0:
		var d2: float = boss["pos"].distance_squared_to(player_pos)
		if d2 < bd:
			best = boss["pos"]
	return best

func _hurt(e: Dictionary, d: float) -> void:
	if e["dead"] >= 0.0:
		return
	e["hp"] -= d
	Engine.get_meta("sfx").play_any(["dagger_1", "dagger_2", "dagger_3", "sword_small_1", "sword_small_2", "sword_small_3"], 0.08)
	_dmg_number(e["pos"], d, e == boss)
	if e["hp"] <= 0.0:
		e["dead"] = 0.0
		e["t"] = 0.0
		if e == boss:
			_finish(true)
		else:
			kills += 1
			kill_streak += 1
			if kill_streak % 25 == 0:
				_add_buff("viento", "Viento veloz", "skill0056", 8.0)
				_log("%d bajas: Viento veloz" % kills)
			_gain(int(e["def"]["exp"]))

func _dmg_number(pos: Vector3, d: float, big: bool) -> void:
	if not Opts_.get_opt("dmg_numbers") or dmg_labels.size() >= int(Opts_.preset()["dmg_labels"]):
		return
	var l := Label3D.new()
	l.text = str(int(round(d)))
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.fixed_size = false
	l.pixel_size = 0.012 if not big else 0.016
	l.font_size = 48
	l.outline_size = 10
	l.modulate = Color(1.0, 0.85, 0.3) if big else Color(1, 1, 1)
	l.position = pos + Vector3(randf_range(-0.3, 0.3), 1.6, 0)
	add_child(l)
	dmg_labels.append({"node": l, "t": 0.0})

func _gain(n: int) -> void:
	xp += n
	xp_total += n
	var need := Save.xp_for_level(level)
	if xp >= need:
		xp -= need
		level += 1
		_add_buff("furia", "Furia", "skill0028", 12.0)
		_log("¡Nivel %d! Furia +30%% daño" % level)
		if Opts_.get_opt("vibration"):
			Input.vibrate_handheld(90)
		hp = minf(max_hp, hp + max_hp * 0.2)
		Engine.get_meta("sfx").play("quest_fanfare_easy", 0.5)
		_level_up_menu()

var _arc_mesh: ArrayMesh
var player_dir_angle := 0.0

func _make_arc() -> ArrayMesh:
	# media luna (sector entre radio 0.55 y 1.0, 130 grados) mirando a +Z
	var verts := PackedVector3Array()
	var idx := PackedInt32Array()
	var n := 18
	var half := deg_to_rad(65.0)
	for i in range(n + 1):
		var a := -half + 2.0 * half * float(i) / float(n)
		var taper := 0.55 + 0.45 * absf(a) / half   # puntas finas
		verts.append(Vector3(sin(a), 0, cos(a)) * 1.0)
		verts.append(Vector3(sin(a), 0, cos(a)) * (1.0 - (1.0 - 0.55) * (1.0 - absf(a) / half) * 0.9 - 0.02 * taper))
	for i in range(n):
		var k := i * 2
		idx.append_array([k, k + 1, k + 2, k + 1, k + 3, k + 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

func _slash(pos: Vector3, ang: float, r: float, col: Color) -> void:
	if not Opts_.preset()["fx"]:
		return
	if _arc_mesh == null:
		_arc_mesh = _make_arc()
	var m := MeshInstance3D.new()
	m.mesh = _arc_mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = col
	mat.no_depth_test = true
	m.material_override = mat
	m.position = pos + Vector3(0, 0.9, 0)
	m.rotation.y = ang
	m.scale = Vector3(r, 1, r)
	add_child(m)
	effects.append({"node": m, "t": 0.0, "mat": mat, "col": col, "slash": true, "ang": ang})

func _ring(pos: Vector3, r: float, col: Color) -> void:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = 0.02
	c.radial_segments = 40
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = col
	c.material = mat
	m.mesh = c
	m.position = pos + Vector3(0, 0.05, 0)
	add_child(m)
	effects.append({"node": m, "t": 0.0, "mat": mat, "col": col})

func _projectiles(dt: float) -> void:
	var keep: Array = []
	for p in projectiles:
		p["pos"] += p["vel"] * dt
		p["life"] -= dt
		var hit := false
		for e in enemies:
			if e["dead"] < 0.0 and e["pos"].distance_squared_to(p["pos"] * Vector3(1, 0, 1)) < 0.7:
				_hurt(e, p["dmg"])
				hit = true
				break
		if not hit and not boss.is_empty() and boss["dead"] < 0.0 and boss["pos"].distance_squared_to(p["pos"] * Vector3(1, 0, 1)) < 2.5:
			_hurt(boss, p["dmg"])
			hit = true
		if not hit and p["life"] > 0.0:
			keep.append(p)
	projectiles = keep

# --- enemigos ---
func _enemies(dt: float) -> void:
	var grid := {}
	for i in range(enemies.size()):
		var e: Dictionary = enemies[i]
		if e["dead"] >= 0.0:
			continue
		var key := Vector2i(int(floorf(e["pos"].x)), int(floorf(e["pos"].z)))
		if not grid.has(key):
			grid[key] = []
		grid[key].append(i)
	var alive: Array = []
	for i in range(enemies.size()):
		var e: Dictionary = enemies[i]
		e["t"] += dt
		if e["dead"] >= 0.0:
			e["dead"] += dt
			if e["dead"] < 0.9:
				alive.append(e)
			continue
		var to: Vector3 = player_pos - e["pos"]
		var dist := to.length()
		var dirv := to / maxf(dist, 0.001)
		var def: Dictionary = e["def"]
		if e.get("stun", 0.0) > 0.0:
			e["stun"] -= dt
			alive.append(e)
			continue
		if dist > 0.7:
			e["pos"] += dirv * def["speed"] * dt
			e["dir"] = SpriteSet.dir_index(dirv.x, dirv.z)
		# separación suave
		var key2 := Vector2i(int(floorf(e["pos"].x)), int(floorf(e["pos"].z)))
		for ox in range(-1, 2):
			for oz in range(-1, 2):
				var l = grid.get(key2 + Vector2i(ox, oz))
				if l == null:
					continue
				for j in l:
					if j != i:
						var d2: Vector3 = e["pos"] - enemies[j]["pos"]
						var dl := d2.length()
						if dl < 0.5 and dl > 0.001:
							e["pos"] += d2 / dl * (0.5 - dl) * 0.5
		if dist < 0.8 + e["size"] * 0.2:
			e["atk"] -= dt
			if e["atk"] <= 0.0:
				e["atk"] = 0.9
				_damage_player(def["damage"] * 0.7)
		alive.append(e)
	enemies = alive
	if not boss.is_empty() and boss["dead"] < 0.0:
		var to2: Vector3 = player_pos - boss["pos"]
		var d3 := to2.length()
		var dv := to2 / maxf(d3, 0.001)
		boss["t"] += dt
		if d3 > 1.6:
			boss["pos"] += dv * boss["def"]["speed"] * dt
			boss["dir"] = SpriteSet.dir_index(dv.x, dv.z)
		else:
			boss["atk"] -= dt
			if boss["atk"] <= 0.0:
				boss["atk"] = 1.2
				_damage_player(boss["def"]["damage"])
		boss["summon"] -= dt
		if boss["summon"] <= 0.0:
			boss["summon"] = boss["def"]["summon_every"]
			for i in range(int(boss["def"]["summon"])):
				_add_enemy("ant_soldier" if i % 3 == 0 else "ant", 2.5, boss["pos"])
	elif not boss.is_empty():
		boss["t"] += dt

func _damage_player(d: float) -> void:
	if hurt_cd > 0.0:
		return
	hurt_cd = 0.25
	cp_idle = 0.0
	if Opts_.get_opt("vibration"):
		Input.vibrate_handheld(40)
	if cp > 0.0:
		var ab := minf(cp, d)
		cp -= ab
		d -= ab
	hp -= d
	if cast_t >= 0.0:
		cast_t = -1.0
		lbl_msg.text = "¡Scroll interrumpido!"
		get_tree().create_timer(1.5).timeout.connect(func(): lbl_msg.text = "")

# --- subir de nivel ---
func _level_up_menu() -> void:
	paused_ui = true
	var pool := [
		{"i": "skill0003", "t": "Golpe poderoso +1 (daño y radio)", "f": func(): w_strike += 1},
		{"i": "skill0016", "t": "Daga arrojadiza +1 (más proyectiles)", "f": func(): w_blade += 1},
		{"i": "skill0100", "t": "Golpe aturdidor +1 (aturde en área)", "f": func(): w_stun += 1},
		{"i": "skill0018", "t": "Aura de fuego +1", "f": func(): w_aura += 1},
		{"i": "skill0028", "t": "Daño +20%", "f": func(): dmg_mult += 0.2},
		{"i": "skill0036", "t": "Área +15%", "f": func(): area_mult += 0.15},
		{"i": "skill0094", "t": "Velocidad de ataque +12%", "f": func(): cd_mult *= 0.88},
		{"i": "skill0056", "t": "Velocidad de movimiento +10%", "f": func(): speed *= 1.1},
		{"i": "skill0150", "t": "HP máximo +25", "f": func(): max_hp += 25.0; hp += 25.0},
		{"i": "skill0094", "t": "Maná máximo +25 y regeneración +2", "f": func(): max_mp += 25.0; mp_regen += 2.0},
		{"i": "skill0150", "t": "CP máximo +20 (escudo)", "f": func(): max_cp += 20.0; cp += 20.0},
		{"i": "skill0021", "t": "Regeneración +1 HP/s", "f": func(): regen += 1.0}
	]
	pool.shuffle()
	for c in overlay.get_children():
		c.queue_free()
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(bg)
	var t := Label.new()
	t.text = "¡Nivel %d!  Elige una mejora" % level
	t.add_theme_font_size_override("font_size", 38)
	t.position = Vector2(380, 130)
	overlay.add_child(t)
	for i in range(3):
		var b := Button.new()
		b.text = pool[i]["t"]
		b.icon = load("res://assets/ui/icons/%s.png" % pool[i]["i"])
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 64)
		b.add_theme_constant_override("h_separation", 18)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.position = Vector2(340, 220 + i * 110)
		b.size = Vector2(600, 90)
		b.add_theme_font_size_override("font_size", 26)
		var fn: Callable = pool[i]["f"]
		b.pressed.connect(func():
			fn.call()
			overlay.visible = false
			paused_ui = false)
		overlay.add_child(b)
	overlay.visible = true
	if OS.has_environment("L2_AUTO"):   # solo pruebas automáticas
		var fn0: Callable = pool[0]["f"]
		fn0.call()
		overlay.visible = false
		paused_ui = false

# --- fin ---
func _finish(victory: bool) -> void:
	if finished:
		return
	finished = true
	var gained := xp_total
	Save.data["xp"] += gained
	while Save.data["xp"] >= 100 * Save.data["level"]:
		Save.data["xp"] -= 100 * Save.data["level"]
		Save.data["level"] += 1
	var text := ""
	if victory:
		var rw: Dictionary = mission["reward"]
		Save.data["adena"] += int(rw["adena"])
		Save.data["xp"] += int(rw["exp"])
		if not (Save.data["missions_done"] as Array).has(mission["id"]):
			(Save.data["missions_done"] as Array).append(mission["id"])
		text = "¡MISIÓN COMPLETADA!\n%s derrotada en %d:%02d\nBajas: %d   EXP: %d   Adena: +%d" % [mission["boss"]["name"], int(t_run) / 60, int(t_run) % 60, kills, gained + int(rw["exp"]), int(rw["adena"])]
	else:
		text = "Has caído.\nSe conserva la EXP (%d), pero no hay recompensa del raid." % gained
	Save.data["adena"] += kills * 2
	Save.save_game()
	_end_overlay(text)

func _end_overlay(text: String) -> void:
	for c in overlay.get_children():
		c.queue_free()
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(bg)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 36)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(240, 160)
	l.size = Vector2(800, 220)
	overlay.add_child(l)
	var b := Button.new()
	b.text = "Volver a Giran"
	b.position = Vector2(440, 440)
	b.size = Vector2(400, 90)
	b.add_theme_font_size_override("font_size", 30)
	b.pressed.connect(func(): exit_to_hub.emit())
	overlay.add_child(b)
	overlay.visible = true

func _on_salir() -> void:
	if finished or paused_ui or cast_t >= 0.0:
		return
	cast_t = 3.0

func _leave(_v: bool) -> void:
	# Scroll of Escape: se conserva EXP y adena, sin recompensas del raid
	var gained := xp_total
	Save.data["xp"] += gained
	while Save.data["xp"] >= 100 * Save.data["level"]:
		Save.data["xp"] -= 100 * Save.data["level"]
		Save.data["level"] += 1
	Save.data["adena"] += kills * 2
	Save.save_game()
	finished = true
	exit_to_hub.emit()

# ---------------------------------------------------------------- dibujo
func _draw_all(dt: float) -> void:
	var pitch := deg_to_rad(cam_pitch)
	var off := Vector3(0, sin(pitch), cos(pitch)) * cam_zoom
	cam.position = cam.position.lerp(player_pos + off, clampf(dt * 8.0, 0.0, 1.0)) if cam.position.length() > 0.0 else player_pos + off
	cam.rotation = Vector3(-pitch, 0, 0)
	layer.begin_frame()
	var ps: SpriteSet = sets["l2fighter"]
	var pmode := "a1" if attack_anim > 0.0 else ("rn" if _move_input().length() > 0.05 else "nu")
	if finished and hp <= 0.0:
		layer.draw(ps, "dt", player_pos, player_dir, player_t, true)
	else:
		layer.draw(ps, pmode, player_pos, player_dir, player_t)
	for e in enemies:
		var s: SpriteSet = sets[e["type"]]
		if e["dead"] >= 0.0:
			layer.draw(s, "dt", e["pos"], e["dir"], e["dead"], true, e["size"])
		else:
			layer.draw(s, "rn", e["pos"], e["dir"], e["t"], false, e["size"])
	if not boss.is_empty():
		var bs: SpriteSet = sets["queen_ant"]
		if boss["dead"] >= 0.0:
			layer.draw(bs, "dt", boss["pos"], boss["dir"], boss["t"], true, boss["size"])
		else:
			var near: bool = boss["pos"].distance_to(player_pos) <= 1.8
			layer.draw(bs, "a1" if near else "rn", boss["pos"], boss["dir"], boss["t"], false, boss["size"])
	layer.end_frame()
	# proyectiles
	var n := mini(projectiles.size(), 200)
	for i in range(n):
		proj_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, projectiles[i]["pos"]))
	proj_mm.visible_instance_count = n
	# numeros de dano
	var dk: Array = []
	for dl in dmg_labels:
		dl["t"] += dt
		var lab: Label3D = dl["node"]
		if dl["t"] > 0.7:
			lab.queue_free()
		else:
			lab.position.y += dt * 1.4
			lab.modulate.a = 1.0 - dl["t"] / 0.7
			dk.append(dl)
	dmg_labels = dk
	# efectos
	var keep: Array = []
	for fx in effects:
		fx["t"] += dt
		var a: float = 1.0 - fx["t"] / 0.35
		if a <= 0.0:
			(fx["node"] as Node).queue_free()
		else:
			var c: Color = fx["col"]
			if fx.has("slash"):
				(fx["node"] as Node3D).rotation.y = fx["ang"] + (fx["t"] / 0.35 - 0.5) * 1.6
			(fx["mat"] as StandardMaterial3D).albedo_color = Color(c.r, c.g, c.b, c.a * a)
			keep.append(fx)
	effects = keep

func _update_target() -> void:
	tgt_tick += 1
	if tgt_tick % 6 != 0:
		return
	var best = null
	var bd := 1e9
	for e in enemies:
		if e["dead"] < 0.0:
			var d: float = e["pos"].distance_squared_to(player_pos)
			if d < bd:
				bd = d
				best = e
	if best == null or bd > 400.0:
		bar_tgt.visible = false
		lbl_tgt.text = ""
		return
	bar_tgt.visible = true
	bar_tgt.max_value = best.get("mhp", best["hp"])
	bar_tgt.value = maxf(0.0, best["hp"])
	var nm: String = str(best["def"].get("name", best["type"])).capitalize()
	lbl_tgt.text = "%s   Nv %d" % [nm, int(best["def"].get("level", 1))]

const CB_SHADER := """
shader_type canvas_item;
uniform sampler2D scr : hint_screen_texture, filter_nearest;
uniform int mode = 0;
void fragment() {
	vec3 c = texture(scr, SCREEN_UV).rgb;
	vec3 s = c;
	if (mode == 1) { s = vec3(dot(c, vec3(0.152286, 1.052583, -0.204868)), dot(c, vec3(0.114503, 0.786281, 0.099216)), dot(c, vec3(-0.003882, -0.048116, 1.051998))); }
	else if (mode == 2) { s = vec3(dot(c, vec3(0.367322, 0.860646, -0.227968)), dot(c, vec3(0.280085, 0.672501, 0.047413)), dot(c, vec3(-0.011820, 0.042940, 0.968881))); }
	else if (mode == 3) { s = vec3(dot(c, vec3(1.255528, -0.076749, -0.178779)), dot(c, vec3(-0.078411, 0.930809, 0.147602)), dot(c, vec3(0.004733, 0.691367, 0.303900))); }
	vec3 e = c - s;
	vec3 o = c + vec3(0.0, e.r * 0.7 + e.g, e.r * 0.7 + e.b);
	if (mode == 3) { o = c + vec3(e.b * 0.7 + e.r, e.b * 0.7 + e.g, 0.0); }
	COLOR = vec4(clamp(o, 0.0, 1.0), 1.0);
}
"""
var mm: Control
var log_lbl: Label
var log_lines: Array = []
var stress_done := false
var stress_samples: Array = []

func _build_colorblind(layer: CanvasLayer) -> void:
	var mode := int(Opts_.get_opt("colorblind"))
	if mode == 0:
		return
	cb_rect = ColorRect.new()
	cb_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	cb_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = CB_SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("mode", mode)
	cb_rect.material = m
	layer.add_child(cb_rect)

func _frame(parent: Control, pos: Vector2, sz: Vector2) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.position = pos
	pc.custom_minimum_size = sz
	pc.size = sz
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(pc)
	return pc

func _build_minimap(root: Control) -> void:
	if Opts_.get_opt("minimap"):
		var fr := _frame(root, Vector2(1140, 190), Vector2(124, 124))
		mm = Control.new()
		mm.custom_minimum_size = Vector2(100, 100)
		mm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fr.add_child(mm)
		mm.draw.connect(_draw_minimap)
	var lf := _frame(root, Vector2(900, 560), Vector2(360, 100))
	log_lbl = Label.new()
	log_lbl.add_theme_font_size_override("font_size", 16)
	log_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lf.add_child(log_lbl)

func _draw_minimap() -> void:
	var c := Vector2(50, 50)
	mm.draw_rect(Rect2(Vector2.ZERO, Vector2(100, 100)), Color(0, 0, 0, 0.45))
	var sc := 2.2
	for e in enemies:
		if e["dead"] < 0.0:
			var d: Vector3 = e["pos"] - player_pos
			var q := c + Vector2(d.x, d.z) * sc
			if q.x > 2 and q.x < 98 and q.y > 2 and q.y < 98:
				mm.draw_rect(Rect2(q - Vector2(1, 1), Vector2(2, 2)), Color(0.9, 0.25, 0.2))
	if not boss.is_empty() and boss["dead"] < 0.0:
		var db: Vector3 = boss["pos"] - player_pos
		var qb := (c + Vector2(db.x, db.z) * sc).clamp(Vector2(4, 4), Vector2(96, 96))
		mm.draw_circle(qb, 4.0, Color(1.0, 0.7, 0.1))
	mm.draw_circle(c, 3.0, Color(0.3, 0.8, 1.0))

func _log(t: String) -> void:
	log_lines.append(t)
	if log_lines.size() > 5:
		log_lines.pop_front()
	if log_lbl:
		log_lbl.text = "\n".join(log_lines)

func _stress_tick(dt: float) -> void:
	if not (Opts_.get_opt("stress") or OS.has_environment("L2_STRESS")):
		return
	while enemies.size() < 300:
		_add_enemy("ant", 12.0 + randf() * 8.0)
	if t_run > 3.0 and not stress_done:
		stress_samples.append(Engine.get_frames_per_second())
	if t_run > 33.0 and not stress_done:
		stress_done = true
		var mn := 9999
		var sm := 0
		for f in stress_samples:
			mn = mini(mn, int(f))
			sm += int(f)
		var msg := "PRUEBA 300 ENEMIGOS: FPS prom %d, mín %d" % [sm / maxi(1, stress_samples.size()), mn]
		_log(msg)
		lbl_msg.text = msg

func _add_buff(id: String, nm: String, icon: String, dur: float) -> void:
	for b in buffs:
		if b["id"] == id:
			b["t"] = dur
			return
	buffs.append({"id": id, "n": nm, "icon": icon, "t": dur, "dur": dur})

func _tick_buffs(dt: float) -> void:
	bdmg = 1.0
	bspd = 1.0
	var keep: Array = []
	for b in buffs:
		b["t"] -= dt
		if b["t"] > 0.0:
			keep.append(b)
			if b["id"] == "furia":
				bdmg = 1.3
			elif b["id"] == "viento":
				bspd = 1.25
	buffs = keep
	mp = minf(max_mp, mp + mp_regen * dt)
	cp_idle += dt
	if cp_idle > 4.0:
		cp = minf(max_cp, cp + 8.0 * dt)

func _draw_buffs() -> void:
	for c in buff_box.get_children():
		c.queue_free()
	var x := 0
	for b in buffs:
		var ic := TextureRect.new()
		ic.texture = load("res://assets/ui/icons/%s.png" % b["icon"])
		ic.position = Vector2(x, 0)
		ic.size = Vector2(32, 32)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_SCALE
		buff_box.add_child(ic)
		var l := Label.new()
		l.text = "%d" % int(ceil(b["t"]))
		l.position = Vector2(x + 2, 30)
		l.add_theme_font_size_override("font_size", 14)
		buff_box.add_child(l)
		x += 38

func _update_hud() -> void:
	if mm and tgt_tick % 3 == 0:
		mm.queue_redraw()
	_update_target()
	_draw_buffs()
	bar_mp.max_value = max_mp
	bar_mp.value = mp
	bar_cp.max_value = max_cp
	bar_cp.value = cp
	lbl_lv.text = str(level)
	_update_skillbar()
	var rem := maxf(0.0, mission["duration"] - t_run)
	lbl_time.text = "%d:%02d" % [int(t_run) / 60, int(t_run) % 60]
	bar_hp.max_value = max_hp
	bar_hp.value = hp
	lbl_hp.text = "HP %d / %d" % [int(ceil(hp)), int(max_hp)]
	bar_xp.max_value = Save.xp_for_level(level)
	bar_xp.value = xp
	lbl_info.text = "Nv %d   Bajas %d   Enemigos %d" % [level, kills, enemies.size()]
	if Opts_.get_opt("show_fps"):
		lbl_info.text += "   FPS %d" % Engine.get_frames_per_second()
	if not boss.is_empty():
		bar_boss.visible = true
		lbl_boss.text = "%s   Nv %d" % [mission["boss"].get("name", "Jefe"), int(mission["boss"].get("level", 40))]
		bar_boss.max_value = boss["max"]
		bar_boss.value = maxf(0.0, boss["hp"])
	if cast_t >= 0.0:
		lbl_msg.text = "Scroll of Escape... %.1f" % cast_t
	elif not boss_spawned and t_run > mission["boss"]["time"] - 10.0 and lbl_msg.text == "":
		lbl_msg.text = "Se acerca un raid boss..."
		get_tree().create_timer(3.0).timeout.connect(func(): lbl_msg.text = "")
