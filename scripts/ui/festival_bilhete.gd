extends PanelContainer
## Suporte de papel inspirado nos ingressos do festival, com picote e cantos cortados.
const Visual = preload("res://scripts/ui/festival_estilo.gd")
var paper := true

func _ready() -> void:
	var padding := StyleBoxEmpty.new()
	padding.set_content_margin_all(24)
	add_theme_stylebox_override("panel", padding)
	resized.connect(queue_redraw)

func _draw() -> void:
	var shape := PackedVector2Array([
		Vector2(10,0), Vector2(size.x-14,0), Vector2(size.x,14),
		Vector2(size.x,size.y-14), Vector2(size.x-14,size.y), Vector2(10,size.y),
		Vector2(0,size.y-10), Vector2(0,size.y*0.60+9), Vector2(8,size.y*0.60),
		Vector2(0,size.y*0.60-9), Vector2(0,10), Vector2(10,0)
	])
	var color := Color("fff1cb") if paper else Color("142b46")
	var border := Color("142b46") if paper else Color("eac67a")
	var shadow := PackedVector2Array()
	for point in shape:
		shadow.append(point + Vector2(4,6))
	draw_colored_polygon(shadow, Color(0.035,0.08,0.14,0.8))
	draw_colored_polygon(shape, color)
	draw_polyline(shape, border, 3, true)
	for i in range(16, int(size.y)-16, 9):
		draw_line(Vector2(size.x-10,i), Vector2(size.x-10,i+3), Color(border,0.45), 1)
	for point in [Vector2(12,12), Vector2(size.x-16,16), Vector2(12,size.y-12), Vector2(size.x-16,size.y-16)]:
		draw_circle(point, 2, Color(border,0.72))
