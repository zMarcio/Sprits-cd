extends RefCounted
## Vocabulário visual compartilhado entre os menus e as fases.
const Type = preload("res://scripts/ui/tipografia_festival.gd")
const TicketButton = preload("res://scripts/ui/botao_bilhete_mapa.gd")
const INK := Color("132c46")
const SURFACE := Color("17394b")
const PAPER := Color("fff4d8")
const GOLD := Color("ffd36a")
const MUTED := Color("b4cbd0")
const TEAL := Color("85d7cc")
static var textures: Dictionary = {}

static func box(color: Color = INK, border: Color = Color("4c6a75"), margin := 16) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(margin)
	style.shadow_color = Color(0.015, 0.04, 0.08, 0.28)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 3)
	return style

static func label(value: String, font_size: int, color: Color = PAPER, factor := 1.0) -> Label:
	var result := Label.new()
	result.text = value
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.add_theme_font_override("font", Type.DISPLAY if font_size >= 22 else (Type.ACTION if font_size >= 17 else Type.BODY))
	result.add_theme_font_size_override("font_size", roundi(font_size * factor))
	result.add_theme_color_override("font_color", color)
	return result

static func button(value: String, factor := 1.0, primary := false, icon := "back", tint := TEAL) -> Button:
	var result := TicketButton.new()
	result.text = value
	result.pictogram = icon
	result.tint = tint
	result.headline = primary
	result.font_points = roundi(17 * factor)
	result.custom_minimum_size = Vector2(ceilf(result.caption_width()), maxf(46.0, 43.0 * factor))
	return result

static func field(control: Control, factor: float = 1.0) -> void:
	control.custom_minimum_size.y = 41 * factor
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	control.add_theme_font_override("font", Type.ACTION)
	control.add_theme_font_size_override("font_size", roundi(16 * factor))
	control.add_theme_stylebox_override("normal", box(Color("142e44"), Color("668b99"), 9))
	control.add_theme_stylebox_override("hover", box(SURFACE, TEAL, 9))
	control.add_theme_stylebox_override("pressed", box(SURFACE.darkened(0.12), GOLD, 9))
	control.add_theme_stylebox_override("hover_pressed", box(SURFACE, GOLD, 9))
	control.add_theme_stylebox_override("disabled", box(Color("293a45"), Color("7b8583"), 9))
	var focus := box(Color.TRANSPARENT, GOLD, 0)
	focus.shadow_size = 0
	focus.set_expand_margin_all(2)
	control.add_theme_stylebox_override("focus", focus)
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		control.add_theme_color_override(state, PAPER)
	control.add_theme_color_override("font_disabled_color", MUTED)
	if control is CheckButton:
		control.add_theme_icon_override("checked", _switch_texture(true))
		control.add_theme_icon_override("unchecked", _switch_texture(false))
	if control is OptionButton:
		control.fit_to_longest_item = false
		control.clip_text = true
		control.add_theme_icon_override("arrow", _arrow_texture())
		control.add_theme_constant_override("arrow_margin", 12)
		var popup: PopupMenu = (control as OptionButton).get_popup()
		popup.add_theme_font_override("font", Type.ACTION)
		popup.add_theme_font_size_override("font_size", roundi(16 * factor))
		popup.add_theme_color_override("font_color", PAPER)
		popup.add_theme_color_override("font_hover_color", INK)
		popup.add_theme_stylebox_override("panel", box(INK, GOLD, 8))
		popup.add_theme_stylebox_override("hover", box(GOLD, GOLD, 5))

static func slider(control: HSlider) -> void:
	control.custom_minimum_size.y = 29
	control.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var rail := box(Color("294858"), Color("537386"), 0)
	rail.content_margin_top = 3
	rail.content_margin_bottom = 3
	rail.shadow_size = 0
	var fill := rail.duplicate() as StyleBoxFlat
	fill.bg_color = GOLD
	fill.border_color = GOLD.darkened(0.12)
	control.add_theme_stylebox_override("slider", rail)
	control.add_theme_stylebox_override("grabber_area", fill)
	control.add_theme_stylebox_override("grabber_area_highlight", fill)
	control.add_theme_icon_override("grabber", _slider_texture(GOLD))
	control.add_theme_icon_override("grabber_highlight", _slider_texture(PAPER))

static func native_action(control: Button, primary := false) -> void:
	field(control)
	control.add_theme_font_override("font", Type.ACTION)
	control.add_theme_stylebox_override("normal", box(GOLD if primary else SURFACE, GOLD if primary else TEAL, 9))
	control.add_theme_stylebox_override("hover", box(PAPER, GOLD, 9))
	control.add_theme_stylebox_override("pressed", box(GOLD, PAPER, 9))
	control.add_theme_color_override("font_color", INK if primary else PAPER)
	control.add_theme_color_override("font_focus_color", INK if primary else PAPER)
	control.add_theme_color_override("font_hover_color", INK)
	control.add_theme_color_override("font_pressed_color", INK)

static func _switch_texture(active: bool) -> Texture2D:
	var key := "switch_on" if active else "switch_off"
	if not textures.has(key):
		var image := Image.create_empty(34, 17, false, Image.FORMAT_RGBA8)
		var rim := GOLD if active else Color("8fa8ae")
		image.fill_rect(Rect2i(2, 1, 30, 15), rim)
		image.fill_rect(Rect2i(0, 4, 34, 9), rim)
		image.fill_rect(Rect2i(2, 4, 30, 9), INK)
		image.fill_rect(Rect2i(20 if active else 5, 4, 9, 9), rim)
		textures[key] = ImageTexture.create_from_image(image)
	return textures[key]

static func _arrow_texture() -> Texture2D:
	if not textures.has("arrow"):
		var image := Image.create_empty(14, 12, false, Image.FORMAT_RGBA8)
		for i in 6:
			image.fill_rect(Rect2i(i + 1, i + 3, 2, 2), GOLD)
			image.fill_rect(Rect2i(11 - i, i + 3, 2, 2), GOLD)
		textures.arrow = ImageTexture.create_from_image(image)
	return textures.arrow

static func _slider_texture(color: Color) -> Texture2D:
	if not textures.has(color):
		var image := Image.create_empty(19, 19, false, Image.FORMAT_RGBA8)
		for y in 19:
			for x in 19:
				var distance := absi(x - 9) + absi(y - 9)
				if distance <= 9:
					image.set_pixel(x, y, color if distance < 8 else INK)
		textures[color] = ImageTexture.create_from_image(image)
	return textures[color]
