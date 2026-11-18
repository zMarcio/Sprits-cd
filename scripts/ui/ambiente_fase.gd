extends RefCounted
## Moldura do campus, áreas de espera e luz sobre a planta existente.
const Layout = preload("res://scripts/jogo/campus_layout.gd")
const UI = preload("res://scripts/ui/atendimento_hud.gd")
const ICONS := [
	"res://assets/gameplay/interface/livro_educacao.png", "res://assets/gameplay/interface/coracao_saude.png",
	"res://assets/gameplay/interface/sanfona_cultura.png", "res://assets/ui/pins/unifor_completo.png"
]

static func frontage(board: Node2D, stage: int) -> void:
	var colors := UI.palette(stage)
	var facade: Color = colors[0]
	var edge: Color = colors[1]
	var frame: Rect2 = board.game.display_area()
	board.draw_rect(Rect2(frame.position.x, 80, frame.size.x, 3), facade)
	board.draw_rect(Rect2(30, 152, 1092, 8), Color(0.08, 0.11, 0.14, 0.38))
	for x in [55, 1043]:
		var origin := Vector2(x, 82)
		var pennant := PackedVector2Array([origin, origin + Vector2(58, 0), origin + Vector2(58, 47), origin + Vector2(29, 66), origin + Vector2(0, 47), origin])
		board.draw_colored_polygon(pennant, facade.darkened(0.10))
		board.draw_polyline(pennant, edge, 2, true)
		board.draw_line(origin + Vector2(-4, 2), origin + Vector2(62, 2), Color("dfc989"), 3, true)
		board.image(board, ICONS[stage], Rect2(origin + Vector2(13, 11), Vector2(32, 32)))

static func queues(board: Node2D, stage: int) -> void:
	var colors := UI.palette(stage)
	var paper: Color = colors[2]
	var edge: Color = colors[1]
	var outer := Rect2(32, 152, 1088, 164)
	UI.plate(board, outer, paper.darkened(0.16), paper.darkened(0.27), 16)
	for x in range(44, 1108, 28):
		for y in range(155, 300, 28):
			board.draw_rect(Rect2(x, y, 27, 27), Color(1, 0.96, 0.74, 0.12 if (x + y) % 3 else 0.19))
	for queue in 3:
		var spot: Vector2 = Layout.SPOTS[queue]
		var bay := Rect2(spot.x - 35, 158, 291, 144)
		UI.plate(board, Rect2(bay.position + Vector2(0, 3), bay.size), Color(0.19, 0.15, 0.11, 0.14), Color.TRANSPARENT, 16, 0)
		UI.plate(board, bay, paper, paper.lightened(0.25), 15, 1)
		for i in 5:
			var at := Layout.queue_position(queue, i) + Vector2(0, 2)
			board.draw_arc(at, 22, 0, TAU, 36, paper.darkened(0.17), 1.2, true)
			if i > 0:
				board.draw_line(at - Vector2(30, 0), at - Vector2(25, 0), paper.darkened(0.22), 1.5, true)
	for x in range(81, 1080, 12):
		board.draw_circle(Vector2(x, 174), 2.6, Color("fff4cf"), true, -1.0, true)
		board.draw_circle(Vector2(x, 174), 1.7, edge.darkened(0.26), true, -1.0, true)

static func lighting(canvas: CanvasItem, stage: int) -> void:
	var r: Rect2 = Layout.WORK.grow(-6)
	var warm: Color = [Color("fff1bb"), Color("fdf3d3"), Color("ffdca2"), Color("fff4bd")][stage]
	canvas.draw_polygon(
		PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([Color(warm, 0.20), Color(warm, 0.05), Color(warm, 0.12), Color(warm, 0.02)])
	)
	# Faixas suaves de luz ficam abaixo dos móveis e não representam colisão.
	for x in [280, 750, 1010]:
		var start := Vector2(x, 359)
		canvas.draw_colored_polygon(PackedVector2Array([start, start + Vector2(25, 0), start + Vector2(61, 239), start + Vector2(10, 239)]), Color(warm, 0.085))
	canvas.draw_rect(Rect2(Layout.WORK.position + Vector2(6, 31), Vector2(Layout.WORK.size.x - 12, 12)), Color(0.12, 0.08, 0.10, 0.10))
