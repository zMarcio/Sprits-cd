extends RefCounted
## Fivelas, placas e pictogramas do mapa, em coordenadas do canvas.
const INK := Color("142b46")
const PAPER := Color("fff1cb")
const GOLD := Color("ffd466")
const TARGET_ICONS := ["book", "sports", "music", "festival"]

static func cut_card(canvas: CanvasItem, rect: Rect2, a: float, b: float, face: Color, border: Color, weight := 2.0) -> void:
	var p := rect.position
	var e := rect.end
	var edge := PackedVector2Array([
		p + Vector2(a, 0), Vector2(e.x - b, p.y), Vector2(e.x, p.y + b),
		Vector2(e.x, e.y - a), e - Vector2(a, 0), Vector2(p.x + b, e.y),
		Vector2(p.x, e.y - b), Vector2(p.x, p.y + a), p + Vector2(a, 0)
	])
	canvas.draw_colored_polygon(edge, face)
	if weight > 0:
		canvas.draw_polyline(edge, border, weight, true)

static func icon(canvas: CanvasItem, kind: String, at: Vector2, tint: Color, scale := 1.0) -> void:
	canvas.draw_set_transform(at, 0.0, Vector2.ONE * scale)
	match kind:
		"book":
			_line(canvas, [Vector2(0, -7), Vector2(-6, -10), Vector2(-11, -8), Vector2(-11, 7),
				Vector2(-6, 6), Vector2(0, 9), Vector2(6, 6), Vector2(11, 7), Vector2(11, -8),
				Vector2(6, -10), Vector2(0, -7), Vector2(0, 9)], tint)
			for side in [-1, 1]:
				canvas.draw_line(Vector2(side * 4, -3), Vector2(side * 8, -4), tint, 1.3, true)
				canvas.draw_line(Vector2(side * 4, 1), Vector2(side * 8, 0), tint, 1.3, true)
		"sports":
			canvas.draw_arc(Vector2.ZERO, 9.5, 0, TAU, 24, tint, 2, true)
			var panel := PackedVector2Array()
			for side in 5:
				var dir := Vector2.from_angle(-PI * 0.5 + side * TAU / 5.0)
				panel.append(dir * 3.8)
				canvas.draw_line(dir * 3.8, dir * 9.1, tint, 1.5, true)
			canvas.draw_colored_polygon(panel, tint)
		"music":
			canvas.draw_rect(Rect2(-11, -8, 4, 16), tint)
			canvas.draw_rect(Rect2(7, -8, 4, 16), tint)
			_line(canvas, [Vector2(-7, -7), Vector2(7, -7), Vector2(7, 7), Vector2(-7, 7), Vector2(-7, -7)], tint)
			for x in [-3, 0, 3]:
				canvas.draw_line(Vector2(x, -5), Vector2(x, 5), tint, 1.4, true)
		"festival":
			_line(canvas, [Vector2(-11, -7), Vector2(0, -3), Vector2(11, -7)], tint)
			for x in [-8, 0, 8]:
				var y := -4 if x == 0 else -6
				canvas.draw_colored_polygon(PackedVector2Array([Vector2(x - 3.6, y), Vector2(x + 3.6, y), Vector2(x, y + 12)]), tint)
		"back":
			_line(canvas, [Vector2(8, -7), Vector2(1, -7), Vector2(1, 7), Vector2(8, 7)], tint)
			_line(canvas, [Vector2(-3, -5), Vector2(-9, 0), Vector2(-3, 5)], tint)
			canvas.draw_line(Vector2(-9, 0), Vector2(5, 0), tint, 2, true)
		"options":
			canvas.draw_arc(Vector2.ZERO, 7, 0, TAU, 24, tint, 3, true)
			canvas.draw_circle(Vector2.ZERO, 2.6, tint, true, -1.0, true)
			for side in 8:
				var dir := Vector2.from_angle(side * TAU / 8.0)
				canvas.draw_line(dir * 7, dir * 10, tint, 2.8, true)
		"save":
			_line(canvas, [Vector2(-9, -9), Vector2(5, -9), Vector2(9, -5), Vector2(9, 9),
				Vector2(-9, 9), Vector2(-9, -9)], tint)
			canvas.draw_rect(Rect2(-5, 2, 10, 6), tint, false, 1.6)
			canvas.draw_line(Vector2(-5, -5), Vector2(3, -5), tint, 2, true)
		"lock":
			canvas.draw_arc(Vector2(0, -1), 5.4, PI, TAU, 14, tint, 2, true)
			canvas.draw_rect(Rect2(-7, -1, 14, 9), tint)
		"check":
			_line(canvas, [Vector2(-8, 0), Vector2(-2, 6), Vector2(8, -6)], tint, 3)
		"play":
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(-7,-9), Vector2(9,0), Vector2(-7,9)]), tint)
		"pause":
			canvas.draw_rect(Rect2(-7,-9,5,18), tint)
			canvas.draw_rect(Rect2(2,-9,5,18), tint)
		"coop":
			for x in [-6, 6]:
				canvas.draw_circle(Vector2(x, -4), 4, tint, true, -1.0, true)
				canvas.draw_rect(Rect2(x-4, 2, 8, 7), tint)
		"help":
			canvas.draw_arc(Vector2(0,-4), 5, PI, TAU * 1.06, 16, tint, 2, true)
			_line(canvas, [Vector2(5,-3), Vector2(0,1), Vector2(0,4)], tint, 2)
			canvas.draw_circle(Vector2(0,8), 1.4, tint)
		"clock":
			canvas.draw_arc(Vector2.ZERO, 9, 0, TAU, 24, tint, 2, true)
			_line(canvas, [Vector2(0,-6), Vector2(0,0), Vector2(5,2)], tint, 2)
		"leaf":
			var points := PackedVector2Array([Vector2(-9,6), Vector2(-6,-4), Vector2(4,-9), Vector2(10,-9), Vector2(8,0), Vector2(3,6), Vector2(-5,8), Vector2(-9,6)])
			canvas.draw_polyline(points, tint, 2, true)
			canvas.draw_line(Vector2(-9,9), Vector2(5,-4), tint, 2, true)
		"map":
			_line(canvas, [Vector2(-10,8), Vector2(-10,-6), Vector2(-3,-9), Vector2(3,-6), Vector2(10,-9),
				Vector2(10,5), Vector2(3,8), Vector2(-3,5), Vector2(-10,8)], tint, 2)
			canvas.draw_line(Vector2(-3,-8), Vector2(-3,5), tint, 1.5, true)
			canvas.draw_line(Vector2(3,-5), Vector2(3,7), tint, 1.5, true)
		"recipe":
			_line(canvas, [Vector2(-7,-9), Vector2(7,-9), Vector2(7,9), Vector2(-7,9), Vector2(-7,-9)], tint, 2)
			for y in [-4,0,4]:
				canvas.draw_line(Vector2(-3,y), Vector2(4,y), tint, 1.5, true)
		"retry":
			canvas.draw_arc(Vector2.ZERO, 8, -PI * 0.6, PI * 1.04, 24, tint, 2, true)
			_line(canvas, [Vector2(-9,-6), Vector2(-9,0), Vector2(-3,0)], tint, 2)
		"quit":
			_line(canvas, [Vector2(1,-8), Vector2(-8,-8), Vector2(-8,8), Vector2(1,8)], tint, 2)
			_line(canvas, [Vector2(2,-5), Vector2(8,0), Vector2(2,5)], tint, 2)
			canvas.draw_line(Vector2(-3,0), Vector2(8,0), tint, 2, true)
		"keyboard":
			canvas.draw_rect(Rect2(-11,-6,22,12), tint, false, 2)
			for x in [-7,-3,1,5]:
				canvas.draw_rect(Rect2(x,-3,2,2), tint)
			canvas.draw_line(Vector2(-6,3), Vector2(6,3), tint, 1.6, true)
		"home":
			_line(canvas, [Vector2(-10,0), Vector2(0,-10), Vector2(10,0), Vector2(7,0), Vector2(7,8),
				Vector2(-7,8), Vector2(-7,0), Vector2(-10,0)], tint, 2)
			canvas.draw_rect(Rect2(-2,3,4,5), tint)
		"arrow":
			_line(canvas, [Vector2(-4, -6), Vector2(3, 0), Vector2(-4, 6)], tint, 2.5)
	canvas.draw_set_transform(Vector2.ZERO)

static func _line(canvas: CanvasItem, points: Array, tint: Color, weight := 1.8) -> void:
	canvas.draw_polyline(PackedVector2Array(points), tint, weight, true)
