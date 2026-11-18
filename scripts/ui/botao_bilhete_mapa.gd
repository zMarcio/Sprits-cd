extends Button
## Bilhete com ícone, picote e relevo, mantendo a interação de um Button nativo.
const Art = preload("res://scripts/ui/grafica_mapa.gd")
const Type = preload("res://scripts/ui/tipografia_festival.gd")
var pictogram := "back"
var headline := false
var paper := false
var danger := false
var display := false
var font_points := 17
var tint := Art.GOLD

func _ready() -> void:
	flat = true
	clip_text = true
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for style in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	for color in ["font_color", "font_hover_color", "font_hover_pressed_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		add_theme_color_override(color, Color.TRANSPARENT)
	add_theme_font_override("font", Type.DISPLAY if display else Type.ACTION)
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	button_down.connect(queue_redraw)
	button_up.connect(queue_redraw)
	toggled.connect(func(_checked: bool): queue_redraw())

func caption_width() -> float:
	var font := Type.DISPLAY if display else Type.ACTION
	var width := 0.0
	for line in text.split("\n"):
		width = maxf(width, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_points).x)
	return width + (90 if headline else 76)

func _draw() -> void:
	var selected := toggle_mode and button_pressed
	var bright := (has_focus() or is_hovered()) and not disabled
	var draw_mode := get_draw_mode()
	var pressed := not toggle_mode and draw_mode in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED]
	var area := Rect2(1, 1 + (2.0 if pressed else 0.0), size.x - 2, size.y - 6)
	var face := Color("173954")
	var border := tint
	var letters := Art.PAPER
	if disabled:
		face = Color("414d50")
		border = Color("b6b09f")
	elif headline or selected:
		face = Color("f2bd49")
		border = Color("ffdf80")
		letters = Art.INK
	elif danger:
		face = Color("6c3440")
		border = Color("ffb5a1")
	elif paper:
		face = Color("f6e7c2")
		letters = Art.INK
	if bright:
		face = face.lightened(0.12)
	Art.cut_card(self, Rect2(area.position + Vector2(0, 4), area.size), 7, 9, Color("0e202e"), Art.INK, 2)
	if has_focus():
		Art.cut_card(self, area.grow(3), 8, 10, Color.TRANSPARENT, Art.PAPER, 1.8)
	Art.cut_card(self, area, 7, 8, face, border, 2)
	Art.cut_card(self, area.grow(-4), 5, 6, Color(face.lightened(0.05), 0.72), Color(border.darkened(0.16) if paper and not headline else border, 0.60), 1)
	var middle := area.get_center().y
	var ring := Vector2(26, middle)
	draw_circle(ring, 13.5, Art.INK, true, -1.0, true)
	draw_circle(ring, 12, border, false, 1.0, true)
	Art.icon(self, "lock" if disabled else pictogram, ring, border, 0.77)
	for y in range(8, int(area.size.y - 7), 5):
		draw_line(Vector2(46, area.position.y + y), Vector2(46, area.position.y + y + 2), Color(letters, 0.43), 1)
	var cue := (headline or selected) and not disabled
	_draw_caption(middle, letters, size.x - 57 - (26 if cue else 8))
	if cue:
		Art.icon(self, "check" if selected else "arrow", Vector2(size.x - 15, middle), letters, 0.8)

func _draw_caption(middle: float, ink: Color, width: float) -> void:
	var lines := text.split("\n")
	var font := Type.DISPLAY if display else Type.ACTION
	var baseline := middle + (font.get_ascent(font_points) - font.get_descent(font_points)) * 0.5
	if lines.size() == 1:
		draw_string(font, Vector2(57, baseline), _fit_caption(font, text, font_points, width), HORIZONTAL_ALIGNMENT_LEFT, -1, font_points, ink)
		return
	var detail_size := roundi(font_points * 0.79)
	draw_string(font, Vector2(57, baseline - font_points * 0.49), _fit_caption(font, lines[0], font_points, width), HORIZONTAL_ALIGNMENT_LEFT, -1, font_points, ink)
	draw_string(Type.BODY, Vector2(57, baseline + font_points * 0.57), _fit_caption(Type.BODY, lines[1], detail_size, width), HORIZONTAL_ALIGNMENT_LEFT, -1, detail_size, ink)

func _fit_caption(font: Font, caption: String, points: int, width: float) -> String:
	if font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x <= width:
		return caption
	var result := caption
	while not result.is_empty() and font.get_string_size(result + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, points).x > width:
		result = result.left(result.length() - 1)
	return result.strip_edges() + "…"
