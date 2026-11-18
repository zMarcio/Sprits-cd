extends Control
## Emblema ilustrado em pixel art e pictogramas nativos independentes do fundo.
const NAVY := Color("142b50")
const PAPER := Color("fff6d9")
const GOLD := Color("ffcf48")
const LOGO = preload("res://assets/ui/menu/logo_pixel_v3.png")
var kind := "logo"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if kind != "logo":
		return
	var artwork := TextureRect.new()
	artwork.texture = LOGO
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	artwork.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
	artwork.tooltip_text = "Caminhos da Unifor — O Desafio do Conhecimento"
	add_child(artwork)
	artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _draw() -> void:
	match kind:
		"play":
			draw_colored_polygon(PackedVector2Array([Vector2(3, 1), Vector2(3, 23), Vector2(22, 12)]), NAVY)
		"coop":
			for x in [6, 19]:
				draw_circle(Vector2(x, 5), 4, NAVY)
				draw_rect(Rect2(x - 4, 11, 8, 10), NAVY)
				draw_rect(Rect2(x - 6, 19, 12, 4), NAVY)
		"album":
			draw_rect(Rect2(1, 3, 23, 19), NAVY, false, 2)
			draw_line(Vector2(12, 3), Vector2(12, 23), NAVY, 2)
			for y in [8, 12, 16]:
				draw_line(Vector2(4, y), Vector2(9, y), NAVY, 1)
				draw_line(Vector2(16, y), Vector2(21, y), NAVY, 1)
		"options":
			for i in 8:
				var direction := Vector2.from_angle(i * TAU / 8)
				draw_line(Vector2(12, 12) + direction * 7, Vector2(12, 12) + direction * 12, NAVY, 5)
			draw_arc(Vector2(12, 12), 6, 0, TAU, 16, NAVY, 4)
		"quit":
			draw_rect(Rect2(1, 1, 10, 22), NAVY, false, 2)
			draw_line(Vector2(6, 12), Vector2(24, 12), NAVY, 3)
			draw_polyline(PackedVector2Array([Vector2(17, 5), Vector2(24, 12), Vector2(17, 19)]), NAVY, 3)
