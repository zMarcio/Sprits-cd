extends Button
## Botão nativo com desenho de placa esmaltada. Foco e seleção são estados distintos.
const Art = preload("res://scripts/ui/grafica_mapa.gd")
const FACE := Color("193950")
var landmark := 0
var available := true
var completed := false
var selected := false
var accent := Color.WHITE

func _ready() -> void:
	flat = true
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for style in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	button_down.connect(queue_redraw)
	button_up.connect(queue_redraw)

func set_selected(value: bool) -> void:
	if selected == value:
		return
	selected = value
	queue_redraw()

func _draw() -> void:
	var area := Rect2(Vector2(4, 8), size - Vector2(8, 14))
	if get_draw_mode() == BaseButton.DRAW_PRESSED:
		area.position.y += 2
	var trim := accent if available else Color("adac98")
	var bright := has_focus() or is_hovered()
	var enamel := FACE if available else Color("444f4d")
	if selected or bright:
		enamel = enamel.lightened(0.13)
	Art.cut_card(self, Rect2(area.position + Vector2(0, 5), area.size), 11, 9, Color("0f202a"), Art.INK, 2)
	if selected:
		Art.cut_card(self, area.grow(4), 12, 11, Art.INK, Art.GOLD, 2.5)
	if has_focus():
		Art.cut_card(self, area.grow(7), 13, 12, Color.TRANSPARENT, Art.PAPER, 1.5)
	Art.cut_card(self, area, 10, 8, enamel, trim, 2.5)
	Art.cut_card(self, area.grow(-5), 7, 5, Color(enamel.lightened(0.08), 0.8), Color(trim, 0.45), 1)
	var center := area.get_center() + Vector2(4, 0)
	Art.icon(self, Art.TARGET_ICONS[landmark], center, Art.PAPER if available else Color("d9d6c4"), 1.21)
	var number := area.position + Vector2(8, 5)
	draw_circle(number, 12, Art.INK, true, -1.0, true)
	draw_circle(number, 9.5, trim, true, -1.0, true)
	var font := preload("res://scripts/ui/tipografia_festival.gd").ACTION
	draw_string(font, number + Vector2(-4, 4), str(landmark + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Art.INK)
	if completed or not available:
		var state := area.end - Vector2(3, 3)
		draw_circle(state, 12, Art.INK, true, -1.0, true)
		draw_circle(state, 9.5, Art.GOLD if completed else Color("b0a58b"), true, -1.0, true)
		Art.icon(self, "check" if completed else "lock", state, Art.INK, 0.66)
