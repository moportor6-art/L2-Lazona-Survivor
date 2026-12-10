extends RefCounted
## Tema visual con texturas originales de L2UI (botones y paneles). Sin class_name (apto para actualizar por paquete).

static func _tex(path: String, m: int, region: Rect2 = Rect2()) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load(path)
	if region.size.x > 0:
		s.region_rect = region
	s.texture_margin_left = m
	s.texture_margin_right = m
	s.texture_margin_top = m
	s.texture_margin_bottom = m
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s

static func make() -> Theme:
	var t := Theme.new()
	var normal := _tex("res://assets/ui/Btn1_normal.png", 8, Rect2(0, 0, 76, 23))
	var hover := _tex("res://assets/ui/Btn1_normalOn.png", 8, Rect2(0, 0, 74, 21))
	var pressed := _tex("res://assets/ui/Btn1_normalOn.png", 8, Rect2(0, 0, 74, 21))
	pressed.modulate_color = Color(0.8, 0.8, 0.9)
	var disabled := _tex("res://assets/ui/DefaultButton.png", 8, Rect2(0, 0, 67, 19))
	t.set_stylebox("normal", "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_stylebox("disabled", "Button", disabled)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", Color(0.93, 0.89, 0.72))
	t.set_color("font_hover_color", "Button", Color(1, 1, 1))
	t.set_color("font_pressed_color", "Button", Color(1, 0.95, 0.7))
	t.set_color("font_disabled_color", "Button", Color(0.55, 0.55, 0.55))
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.05, 0.06, 0.1, 0.94)
	panel.set_border_width_all(2)
	panel.border_color = Color(0.62, 0.5, 0.28)
	panel.set_corner_radius_all(3)
	panel.set_content_margin_all(16)
	t.set_stylebox("panel", "PanelContainer", panel)
	return t
