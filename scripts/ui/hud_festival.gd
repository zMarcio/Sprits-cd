extends RefCounted
## Os dados vêm da rodada. As formas evocam ingressos e crachás de voluntário.
const INK := Color("142b46")
const PAPER := Color("fff1cc")
const GOLD := Color("ffd36a")
const TEAL := Color("88d6ce")
const PINS := [
	preload("res://assets/ui/pins/cordel_completo.png"),
	preload("res://assets/ui/pins/forro_completo.png"),
	preload("res://assets/ui/pins/renda_completo.png"),
	preload("res://assets/ui/pins/unifor_completo.png")
]
const AREAS := ["Biblioteca", "Parque", "Espaço Cultural", "Festival"]
const PORTRAITS := [
	preload("res://personagens/01_calouro/frente_parado.tres"),
	preload("res://personagens/02_caloura/frente_parado.tres")
]

static func ticket(canvas: CanvasItem, rect: Rect2, color: Color, border: Color, notch := 7.0) -> void:
	var corners := PackedVector2Array([
		rect.position + Vector2(notch, 0), rect.position + Vector2(rect.size.x-notch, 0),
		Vector2(rect.end.x, rect.position.y+notch), Vector2(rect.end.x, rect.end.y-notch),
		rect.end - Vector2(notch, 0), Vector2(rect.position.x+notch, rect.end.y),
		Vector2(rect.position.x, rect.end.y-notch), rect.position + Vector2(0, notch),
		rect.position + Vector2(notch, 0)
	])
	var shadow := corners.duplicate()
	for i in shadow.size():
		shadow[i] += Vector2(0, 3)
	canvas.draw_colored_polygon(shadow, Color(0.03,0.06,0.12,0.72))
	canvas.draw_colored_polygon(corners, color)
	canvas.draw_polyline(corners, border, 2, true)

static func header(board: Node2D, canvas: CanvasItem) -> void:
	var game = board.game
	var state = game.round_state
	var stage: int = game.selected_phase
	var accent: Color = [Color("87cbdc"), Color("9acb86"), Color("f5aa92"), GOLD][stage]
	canvas.draw_rect(Rect2(0,0,1152,80), Color("0d2335"))
	var frame: Rect2 = game.display_area()
	canvas.draw_line(Vector2(frame.position.x,79), Vector2(frame.end.x,79), accent, 2)
	ticket(canvas, Rect2(16,8,196,62), PAPER, accent)
	var remaining := maxi(0, ceili(state.remaining))
	var timer := "%02d:%02d" % [remaining / 60, remaining % 60]
	var urgency := Color("8e393c") if remaining <= 20 and not state.tranquil else INK
	board.text(canvas, "RITMO LIVRE" if state.tranquil else "TEMPO RESTANTE", Vector2(34,29), 10, INK)
	board.text(canvas, "Sem limite" if state.tranquil else timer, Vector2(34,59), 22, urgency)
	canvas.draw_texture_rect(PINS[stage], Rect2(234,12,50,50), false)
	board.text(canvas, "PARADA %02d" % (stage + 1), Vector2(296,29), 10, accent)
	board.text(canvas, AREAS[stage], Vector2(296,57), 17, PAPER)
	ticket(canvas, Rect2(531,8,392,62), INK, accent)
	board.text(canvas, "%d / %d pontos" % [state.points, state.phase.goal], Vector2(547,35), 16, PAPER)
	var measure := Rect2(548,46,342,9)
	canvas.draw_rect(measure, Color("395468"))
	canvas.draw_rect(Rect2(measure.position, Vector2(measure.size.x * clampf(float(state.points) / float(state.phase.goal),0,1),measure.size.y)), accent)
	for mark in range(1,4):
		var x := measure.position.x + measure.size.x * mark / 4.0
		canvas.draw_line(Vector2(x,44), Vector2(x,57), Color("0d2335"), 2)
	if state.passed:
		board.text(canvas, "✓", Vector2(893,57), 12, GOLD)
	ticket(canvas, Rect2(942,8,194,62), Color("243f57"), GOLD)
	board.text(canvas, "COMBO  +%d%%" % mini(state.combo,15), Vector2(957,33), 12, GOLD)
	board.text(canvas, "Esc / Start · Pausa", Vector2(957,56), 10, PAPER)

static func player_badge(canvas: CanvasItem, index: int, x: float, carrying: bool) -> void:
	var tint := TEAL if index == 0 else GOLD
	ticket(canvas, Rect2(x,674,546,43), INK, tint)
	ticket(canvas, Rect2(x+41,679,36,34), Color("315464") if carrying else Color("233d55"), tint, 5)
	var character := 1 if SessaoJogador.appearance_for(index+1) == "menina" else 0
	canvas.draw_texture_rect(PORTRAITS[character], Rect2(x+6,678,17,37), false)
