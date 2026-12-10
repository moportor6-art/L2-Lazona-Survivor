extends Node
## Controla el flujo: Giran (hub) <-> misión.

var _current: Node = null

func _ready() -> void:
	Save.load_game()
	var sfx := preload("res://scripts/Sfx.gd").new()
	add_child(sfx)
	preload("res://scripts/Opts.gd").apply()
	show_hub()
	if OS.has_environment("L2_SHOT"):
		_test_shots()

## Solo para pruebas automáticas (L2_SHOT=<carpeta>): captura el hub y la misión.
func _test_shots() -> void:
	var dir := OS.get_environment("L2_SHOT")
	await get_tree().create_timer(float(OS.get_environment("L2_HUBWAIT")) if OS.has_environment("L2_HUBWAIT") else 1.0).timeout
	get_viewport().get_texture().get_image().save_png(dir + "/hub.png")
	start_mission("res://data/missions/ant_nest.json")
	var secs := float(OS.get_environment("L2_SECS")) if OS.has_environment("L2_SECS") else 8.0
	if OS.has_environment("L2_TS"):
		Engine.time_scale = float(OS.get_environment("L2_TS"))
	var n := 0
	while secs > 0.0:
		await get_tree().create_timer(minf(secs, 4.0), true, false, true).timeout
		secs -= 4.0
		n += 1
		get_viewport().get_texture().get_image().save_png(dir + "/game_%d.png" % n)
	get_tree().quit()

const GiranScript = preload("res://scripts/Giran.gd")

func show_hub() -> void:
	# Giran en 3D si el paquete giran.pck está instalado; si no, el menú de siempre.
	if GiranScript.available() and not OS.has_environment("L2_NOCITY"):
		show_city()
	else:
		show_menu()

func show_menu() -> void:
	Engine.get_meta("sfx").music("hub")
	_swap(Hub.new())

func show_city() -> void:
	Engine.get_meta("sfx").music("hub")
	_swap(GiranScript.new())

func start_mission(mission_path: String) -> void:
	Engine.get_meta("sfx").music("mision")
	var g := Game.new()
	g.mission_path = mission_path
	_swap(g)

func _swap(n: Node) -> void:
	if _current:
		_current.queue_free()
	_current = n
	add_child(n)
	if n.has_signal("exit_to_hub"):
		n.connect("exit_to_hub", show_hub)
	if n.has_signal("open_menu"):
		n.connect("open_menu", show_menu)
	if n.has_signal("go_city"):
		n.connect("go_city", show_city)
	if n.has_signal("start_mission"):
		n.connect("start_mission", start_mission)
