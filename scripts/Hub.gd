class_name Hub
extends Control
## Giran (menú de ciudad). Por ahora: misión disponible y datos del personaje.

signal start_mission(path: String)
signal go_city

var _updater: Updater
var _upd_label: Label
var _upd_btn: Button
var _upd_info: Dictionary = {}
var _applied := false

func _ready() -> void:
	theme = preload("res://scripts/L2Theme.gd").make()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.11, 0.17)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.custom_minimum_size = Vector2(720, 0)
	box.position = Vector2(280, 16)
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	var title := Label.new()
	title.text = "GIRAN"
	title.add_theme_font_size_override("font_size", 44)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var info := Label.new()
	info.text = "Nivel %d   ·   EXP %d   ·   Adena %d" % [Save.data["level"], Save.data["xp"], Save.data["adena"]]
	info.add_theme_font_size_override("font_size", 26)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(info)
	var done: Array = Save.data["missions_done"]
	var b := Button.new()
	b.text = "Mision: Ant Nest (Demo)  -  Queen Ant" + ("   [completada]" if done.has("ant_nest") else "")
	b.custom_minimum_size = Vector2(0, 72)
	b.add_theme_font_size_override("font_size", 26)
	b.pressed.connect(func(): start_mission.emit("res://data/missions/ant_nest.json"))
	box.add_child(b)
	var ob := Button.new()
	ob.text = "Opciones (sonido y gráficos)"
	ob.custom_minimum_size = Vector2(0, 56)
	ob.add_theme_font_size_override("font_size", 22)
	ob.pressed.connect(func(): add_child(preload("res://scripts/OptionsPanel.gd").new()))
	box.add_child(ob)
	if preload("res://scripts/Giran.gd").available():
		var gb := Button.new()
		gb.text = "Volver a Giran (ciudad en 3D)"
		gb.custom_minimum_size = Vector2(0, 56)
		gb.add_theme_font_size_override("font_size", 22)
		gb.pressed.connect(func(): go_city.emit())
		box.add_child(gb)
	var cr := Button.new()
	cr.text = "Créditos"
	cr.custom_minimum_size = Vector2(0, 48)
	cr.add_theme_font_size_override("font_size", 20)
	cr.pressed.connect(_show_credits)
	box.add_child(cr)
	var note := Label.new()
	note.text = "Controles: WASD / joystick tactil (mitad izquierda). Ataque automatico.\nSalir de la mision: boton Salir (lanza el Scroll of Escape)."
	note.add_theme_font_size_override("font_size", 20)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD
	box.add_child(note)
	_upd_label = Label.new()
	_upd_label.add_theme_font_size_override("font_size", 20)
	_upd_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_upd_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	box.add_child(_upd_label)
	_upd_btn = Button.new()
	_upd_btn.text = "Buscar actualizaciones"
	_upd_btn.custom_minimum_size = Vector2(0, 56)
	_upd_btn.add_theme_font_size_override("font_size", 22)
	_upd_btn.pressed.connect(_on_upd_pressed)
	box.add_child(_upd_btn)
	_updater = Updater.new()
	add_child(_updater)
	_updater.status.connect(func(t, _p): _upd_label.text = t)
	_updater.finished.connect(func(ok, t):
		_upd_label.text = t
		_upd_btn.disabled = false
		_upd_info = {}
		_upd_btn.text = "Cerrar el juego para aplicar" if ok else "Buscar actualizaciones"
		_applied = ok)
	_check_updates(true)
	var ver := Label.new()
	ver.text = "L2 La Zona Survivor - build %s (%s) - proyecto de fans, gratuito y sin fines de lucro" % [Updater.local_info().get("build", 0), Updater.local_info().get("version", "?")] + " - paquetes %d" % int(Engine.get_meta("packs_loaded", 0))
	ver.add_theme_font_size_override("font_size", 16)
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(ver)

func _check_updates(silent: bool) -> void:
	_upd_btn.disabled = true
	_upd_label.text = "Buscando actualizaciones..."
	_upd_info = await _updater.check()
	_upd_btn.disabled = false
	if OS.has_environment("L2_AUTO_UPDATE") and not _upd_info.is_empty():   # solo pruebas
		_on_upd_pressed()
		return
	if _upd_info.is_empty():
		if _updater.last_error != "":
			_upd_label.text = "No se pudo buscar actualizaciones: %s." % _updater.last_error
		else:
			_upd_label.text = "" if silent else "Estás al día (servidor: build %s, tu juego: build %s)." % [_updater.remote.get("build", "?"), Updater.local_info().get("build", 0)]
		_upd_btn.text = "Buscar actualizaciones"
		return
	var notes := ""
	for n in _upd_info["notes"]:
		notes += "\n- " + String(n)
	if _upd_info["needs_apk"]:
		_upd_label.text = "Nueva versión %s: hay que descargar la APK nueva.%s" % [_upd_info["version"], notes]
		_upd_btn.text = "Descargar APK"
	else:
		_upd_label.text = "Nueva versión %s (%.1f MB).%s" % [_upd_info["version"], float(_upd_info["size"]) / 1048576.0, notes]
		_upd_btn.text = "Actualizar ahora"

func _on_upd_pressed() -> void:
	if _applied:
		get_tree().quit()
	elif _upd_info.is_empty():
		_check_updates(false)
	elif _upd_info["needs_apk"]:
		_updater.open_releases()
	else:
		_upd_btn.disabled = true
		_updater.apply(_upd_info)

func _show_credits() -> void:
	var ov := ColorRect.new()
	ov.color = Color(0, 0, 0, 0.85)
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ov)
	var l := Label.new()
	l.text = "L2 LA ZONA SURVIVOR\n\nProyecto de aficionados, gratuito, sin donaciones ni fines de lucro.\nLineage 2 es propiedad de NCSoft; recursos usados con su autorización.\nHecho con Godot 4.3.\nHerramientas abiertas: UE Viewer, acmi/L2crypt, aCis (datos).\n\nToca para cerrar."
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 26)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.offset_left = 140
	l.offset_right = -140
	ov.add_child(l)
	ov.gui_input.connect(func(ev):
		if ev is InputEventMouseButton or ev is InputEventScreenTouch:
			ov.queue_free())
