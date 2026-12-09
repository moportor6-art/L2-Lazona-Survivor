class_name Hub
extends Control
## Giran (menú de ciudad). Por ahora: misión disponible y datos del personaje.

signal start_mission(path: String)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.11, 0.17)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.custom_minimum_size = Vector2(560, 0)
	box.position = Vector2(360, 120)
	box.add_theme_constant_override("separation", 18)
	add_child(box)
	var title := Label.new()
	title.text = "GIRAN"
	title.add_theme_font_size_override("font_size", 64)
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
	b.custom_minimum_size = Vector2(0, 90)
	b.add_theme_font_size_override("font_size", 26)
	b.pressed.connect(func(): start_mission.emit("res://data/missions/ant_nest.json"))
	box.add_child(b)
	var note := Label.new()
	note.text = "Controles: WASD / joystick tactil (mitad izquierda). Ataque automatico.\nSalir de la mision: boton Salir (lanza el Scroll of Escape)."
	note.add_theme_font_size_override("font_size", 20)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD
	box.add_child(note)
	var ver := Label.new()
	ver.text = "L2 La Zona Survivor - version de prueba 0.3 - proyecto de fans, gratuito y sin fines de lucro"
	ver.add_theme_font_size_override("font_size", 16)
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(ver)
