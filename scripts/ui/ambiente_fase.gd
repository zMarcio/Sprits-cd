extends RefCounted
## Moldura do campus, passarelas semitransparentes de fila/saída e iluminação da arena.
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
	for x in [55, 1043]:
		var origin := Vector2(x, 82)
		var pennant := PackedVector2Array([origin, origin + Vector2(58, 0), origin + Vector2(58, 47), origin + Vector2(29, 66), origin + Vector2(0, 47), origin])
		board.draw_colored_polygon(pennant, facade.darkened(0.10))
		board.draw_polyline(pennant, edge, 2, true)
		board.draw_line(origin + Vector2(-4, 2), origin + Vector2(62, 2), Color("dfc989"), 3, true)
		board.image(board, ICONS[stage], Rect2(origin + Vector2(13, 11), Vector2(32, 32)))

static func queues(board: Node2D, stage: int) -> void:
	var colors := UI.palette(stage)
	var facade: Color = colors[0]
	var edge: Color = colors[1]
	var paper: Color = colors[2]

	# Terraço superior semitransparente: preserva a visão do cenário de fundo com contraste para balões.
	var outer := Rect2(36, 152, 1102, 154)
	UI.plate(board, outer, Color(0.05, 0.10, 0.15, 0.34), Color(edge, 0.32), 14, 1)

	# Passarela superior de circulação (ENTRADA -> filas -> corredor lateral).
	var top_walkway := Rect2(44, 158, 1088, 26)
	UI.plate(board, top_walkway, Color(facade.darkened(0.22), 0.72), Color(edge, 0.42), 8, 1)
	for x in range(60, 1116, 36):
		board.draw_line(Vector2(x, 161), Vector2(x, 181), Color(paper, 0.12), 1)

	# Passarela lateral direita que conduz os alunos atendidos até a porta SAÍDA.
	var side_walkway := Rect2(1104, 158, 32, 352)
	UI.plate(board, side_walkway, Color(facade.darkened(0.22), 0.74), Color(edge, 0.45), 8, 1)
	for y in range(190, 502, 28):
		board.draw_line(Vector2(1108, y), Vector2(1132, y), Color(paper, 0.14), 1)

	# Baias de fila ao nível dos pés dos alunos (y = 248..300), liberando o fundo entre y = 186..246.
	for queue in 3:
		var spot: Vector2 = Layout.SPOTS[queue]
		var access := Rect2(spot.x - 18, 182, 36, 70)
		UI.plate(board, access, Color(facade.darkened(0.18), 0.52), Color(edge, 0.25), 6, 1)

		var bay := Rect2(spot.x - 32, 248, 286, 50)
		UI.plate(board, Rect2(bay.position + Vector2(0, 3), bay.size), Color(0.03, 0.06, 0.09, 0.36), Color.TRANSPARENT, 12, 0)
		UI.plate(board, bay, Color(facade.darkened(0.12), 0.80), Color(edge, 0.58), 12, 1)
		board.draw_rect(Rect2(bay.position + Vector2(8, 4), Vector2(bay.size.x - 16, 2)), Color(paper, 0.22))

		for i in 5:
			var at := Layout.queue_position(queue, i) + Vector2(0, 2)
			var is_first := i == 0
			var pad_fill := Color(paper, 0.28) if is_first else Color(paper, 0.14)
			var pad_ring := Color("ffd369") if is_first else Color(edge, 0.55)
			board.draw_circle(at, 18, pad_fill, true, -1.0, true)
			board.draw_arc(at, 18, 0, TAU, 32, pad_ring, 1.8 if is_first else 1.2, true)
			if i > 0:
				board.draw_line(at - Vector2(36, 0), at - Vector2(20, 0), Color(edge, 0.45), 2.0, true)

static func lighting(canvas: CanvasItem, stage: int) -> void:
	var r: Rect2 = Layout.WORK.grow(-6)
	var warm: Color = [Color("fff1bb"), Color("fdf3d3"), Color("ffdca2"), Color("fff4bd")][stage]
	canvas.draw_polygon(
		PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([Color(warm, 0.16), Color(warm, 0.04), Color(warm, 0.10), Color(warm, 0.02)])
	)
	for x in [280, 750, 1010]:
		var start := Vector2(x, 359)
		canvas.draw_colored_polygon(PackedVector2Array([start, start + Vector2(25, 0), start + Vector2(61, 239), start + Vector2(10, 239)]), Color(warm, 0.07))
	# Sombra interna projetada pelo balcão superior e paredes laterais sobre o piso.
	canvas.draw_rect(Rect2(Layout.WORK.position + Vector2(12, 34), Vector2(Layout.WORK.size.x - 24, 14)), Color(0.05, 0.08, 0.12, 0.18))
	canvas.draw_rect(Rect2(Layout.WORK.position + Vector2(12, 48), Vector2(10, Layout.WORK.size.y - 60)), Color(0.05, 0.08, 0.12, 0.10))
	canvas.draw_rect(Rect2(Vector2(Layout.WORK.end.x - 22, Layout.WORK.position.y + 48), Vector2(10, Layout.WORK.size.y - 60)), Color(0.05, 0.08, 0.12, 0.10))
