extends Node2D
## Feedback no mundo, acionado depois de validar uma interação.
const Visual = preload("res://scripts/jogador/expressao_calouro.gd")
const TITLES := {"collect":"PEGOU", "take":"RETIRADO", "deposit":"NA MESA", "craft":"KIT PRONTO",
	"correct":"ENTREGUE", "health":"ACOLHIDO", "discard":"DESCARTADO", "rival":"AFASTADO", "error":"!"}
var kind: String
var item: Texture2D
var source: Vector2
var destination: Vector2
var elapsed := 0.0
var duration := 0.68
var detail := ""
var reduced := false

func present() -> void:
	z_index = 4
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= duration:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var progress := clampf(elapsed / duration, 0, 1)
	var accent: Color = Visual.COLORS.get(kind, Color.WHITE)
	var alpha := 1.0 if reduced else (1.0 - smoothstep(0.62, 1.0, progress))
	if item != null and not reduced and elapsed < 0.25:
		var travel := clampf(elapsed / 0.25, 0, 1)
		var path := source.lerp(destination, smoothstep(0, 1, travel)) - Vector2(0, sin(travel * PI) * 17)
		var side := 24.0 if kind != "discard" else lerpf(24, 8, travel)
		draw_set_transform(path, travel * 0.65 if kind == "discard" else sin(travel * PI) * 0.15)
		draw_texture_rect(item, Rect2(Vector2.ONE * (-side * 0.5), Vector2.ONE * side), false, Color(1,1,1,1 - smoothstep(0.72, 1.0, travel)))
		draw_set_transform(Vector2.ZERO)
	var point := Vector2(0, -44 if reduced else (-44 - 12 * progress))
	var label: String = TITLES.get(kind, "") + detail
	var font := preload("res://scripts/ui/tipografia_festival.gd").ACTION
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 15
	var badge := Rect2(point - Vector2(width * 0.5, 15), Vector2(width, 20))
	draw_rect(badge, Color(0.07, 0.16, 0.24, alpha * 0.94))
	draw_rect(badge, Color(accent, alpha), false, 1)
	draw_string(font, point - Vector2(width * 0.5 - 7, 0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(accent, alpha))
	if not reduced and kind in ["craft", "correct", "health"]:
		for i in 6:
			var direction := Vector2.from_angle(i * TAU / 6.0)
			var spark := direction * (14.0 + progress * 36.0)
			draw_rect(Rect2(spark - Vector2(1, 1), Vector2(3, 3)), Color(accent, alpha * (1.0 - progress)))
