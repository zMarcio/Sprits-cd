extends RefCounted
## Placas dos passa-pratos e cartões dos alunos com leitura rápida estilo Overcooked.
const Art = preload("res://scripts/ui/grafica_mapa.gd")
const Layout = preload("res://scripts/jogo/campus_layout.gd")
const PAPER := Color("fff5db")
const INK := Color("193344")
const GOLD := Color("ffd369")
const PALETTES := [
	[Color("123751"), Color("64d4ec"), Color("f1e2c1")],
	[Color("164345"), Color("79dfaf"), Color("eee8cc")],
	[Color("473043"), Color("f2a694"), Color("f4dfc6")],
	[Color("26344a"), Color("ffd477"), Color("f5e5bd")]
]
const KIT_LABELS := {
	"kit_medicina": "Kit de\nMedicina", "kit_direito": "Kit de\nDireito",
	"kit_enade": "Kit ENADE", "kit_antiestresse": "Kit\nAntiestresse",
	"kit_energia": "Combo\nEnergia", "kit_cordel": "Varal de\nCordel", "kit_forro": "Trio de\nForró"
}
static var skins: Dictionary = {}

static func palette(stage: int) -> Array:
	return PALETTES[stage]

static func plate(canvas: CanvasItem, rect: Rect2, face: Color, edge: Color, radius: int, weight := 2) -> void:
	var key := [face, edge, radius, weight]
	if not skins.has(key):
		var style := StyleBoxFlat.new()
		style.bg_color = face
		style.border_color = edge
		style.set_border_width_all(weight)
		style.set_corner_radius_all(radius)
		style.anti_aliasing = true
		skins[key] = style
	canvas.draw_style_box(skins[key], rect)

static func centered(board: Node2D, canvas: CanvasItem, value: String, rect: Rect2, baseline: float, size: int, color: Color) -> void:
	var text_value: String = board.fit_label(value, size, rect.size.x)
	var pixels := roundi(size * float(board.game.store.options.scale))
	var width: float = board.font.get_string_size(text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x
	board.text(canvas, text_value, Vector2(rect.get_center().x - width * 0.5, baseline), size, color)

static func receipt_rect(queue: int) -> Rect2:
	return Rect2(Layout.delivery_rect(queue).end.x + 5, 296, 234, 59)

static func student_rect(position: Vector2) -> Rect2:
	return Rect2(position + Vector2(-26, -120), Vector2(52, 55))

static func draw_counter(board: Node2D, canvas: CanvasItem, queue: int, focus: Array) -> void:
	var game = board.game
	var state = game.round_state
	var colors := palette(game.selected_phase)
	var outline: Color = colors[1]
	var r := receipt_rect(queue)
	var count: int = state.queues[queue].size()
	var area = game.delivery_visuals[queue]
	var status: String = area.display_state()
	var accepted := status == "ENTREGUE ✓"
	var rejected := status == "RECUSADO !"
	var colorblind: bool = game.store.options.colorblind
	var success := Color("8be0ff") if colorblind else Color("90edb9")
	var warning := Color("ffb3e9") if colorblind else Color("ffc09a")
	if accepted:
		outline = success
	elif rejected:
		outline = warning
	if not focus.is_empty() and not game.store.options.reduced:
		var halo := snappedf(0.22 + sin(float(state.elapsed) * 5.5) * 0.08, 0.025)
		plate(canvas, r.grow(4), Color(outline, 0.10), Color(outline, halo), 14)
	plate(canvas, Rect2(r.position + Vector2(1, 5), r.size), Color(0.03, 0.06, 0.10, 0.52), Color.TRANSPARENT, 10, 0)
	plate(canvas, r, colors[0], outline, 10)
	var at := r.position
	var divider := Rect2(at + Vector2(8, 24), Vector2(r.size.x - 16, 1))
	canvas.draw_rect(divider, Color(outline, 0.38))
	var stamp := at + Vector2(16, 12)
	canvas.draw_circle(stamp, 11.5, INK, true, -1.0, true)
	canvas.draw_circle(stamp, 10.0, GOLD, true, -1.0, true)
	centered(board, canvas, str(queue + 1), Rect2(stamp - Vector2(12, 0), Vector2(24, 1)), stamp.y + 4, 11, INK)
	board.text(canvas, "PONTO %d" % (queue + 1), at + Vector2(31, 17), 12, PAPER)

	# Pílula de ocupação da fila no canto superior direito
	var pill_rect := Rect2(r.end.x - 42, at.y + 3, 36, 18)
	plate(canvas, pill_rect, colors[0].darkened(0.28), Color(outline, 0.55), 6, 1)
	centered(board, canvas, "%d/5" % count, pill_rect, at.y + 16, 11, outline)

	if count == 0:
		var empty_box := Rect2(at + Vector2(10, 28), Vector2(r.size.x - 20, 25))
		plate(canvas, empty_box, colors[0].darkened(0.18), Color(outline, 0.20), 6, 1)
		centered(board, canvas, status, empty_box, at.y + 45, 11, outline if accepted or rejected else Color("c8dae2"))
		return

	var student: Dictionary = state.students[state.queues[queue][0]]
	var recipe: Dictionary = state.catalog.recipe_for(student.kit)

	# Moldura clara em destaque para o ícone do kit pedido (28x28)
	plate(canvas, Rect2(at + Vector2(7, 26), Vector2(32, 29)), PAPER, GOLD.darkened(0.15), 6, 1)
	board.image(canvas, student.kit, Rect2(at + Vector2(9, 27), Vector2(28, 28)))

	var kit_name: String = KIT_LABELS.get(student.kit, recipe.get("name", student.kit))
	var lines := kit_name.split("\n")
	for i in lines.size():
		var baseline := 46.0 if lines.size() == 1 else 39.0 + i * 13.5
		board.text(canvas, board.fit_label(lines[i], 11, 96), at + Vector2(43, baseline), 11, PAPER)

	# Ingredientes ampliados (slots 20x20 sobre fundo claro) para leitura imediata
	var ingredients: Array = recipe.get("ingredients", [])
	var ing_start_x := 184.0 - ingredients.size() * 21.0
	for i in ingredients.size():
		var slot := Rect2(at + Vector2(ing_start_x + i * 21, 2), Vector2(20, 20))
		plate(canvas, slot, PAPER, INK.lightened(0.15), 4, 1)
		board.image(canvas, ingredients[i], slot.grow(-1))

	var action := _action(board, focus, student, status)
	var action_ink := Color("143444")
	var chip := Color("cfecf1") if status in ["ENTREGAR", "ACOLHER"] else Color("aec0ca")
	if action.bright or accepted:
		chip = success
	elif rejected:
		chip = warning
	var button_rect := Rect2(at + Vector2(141, 27), Vector2(85, 27))
	var lip := Rect2(button_rect.position + Vector2(0, 2), button_rect.size)
	Art.cut_card(canvas, lip, 4, 5, Color("152b3a"), Color.TRANSPARENT, 0)
	Art.cut_card(canvas, button_rect, 4, 5, chip, chip.lightened(0.25), 1)
	Art.cut_card(canvas, button_rect.grow(-2.5), 3, 3, Color.TRANSPARENT, Color(action_ink, 0.32), 1)
	var caption_rect := button_rect.grow(-3)
	if action.bright or accepted:
		var seal := Vector2(button_rect.position.x + 9, button_rect.get_center().y)
		Art.icon(canvas, "check" if accepted else "arrow", seal, action_ink, 0.39)
		caption_rect.position.x += 13
		caption_rect.size.x -= 13
	centered(board, canvas, action.label, caption_rect, at.y + (40 if action.has("key") else 45), 9, action_ink)
	if action.has("key"):
		centered(board, canvas, action.key, caption_rect, at.y + 50, 7, action_ink)

static func _action(board: Node2D, focus: Array, student: Dictionary, state: String) -> Dictionary:
	var game = board.game
	if state not in ["ENTREGAR", "ACOLHER"]:
		return {"label": state.replace("RECUSADO !", "RECUSADO").replace("ENTREGUE ✓", "ENTREGUE"), "bright": false}
	for index in focus:
		if game.round_state.hands[index] == student.kit:
			return {"label": "ENTREGAR", "key": game.action_hint("interagir", index), "bright": true}
	if state == "ACOLHER":
		if not focus.is_empty():
			return {"label": "ACOLHER", "key": game.action_hint("encaminhar", focus[0]), "bright": true}
		return {"label": "ACOLHER", "bright": false}
	return {"label": "LEVE O KIT" if not focus.is_empty() else "ENTREGAR", "bright": false}

static func delivery_hint(board: Node2D, queue: int, player: int) -> Array[String]:
	var game = board.game
	var state = game.round_state
	var title := "Janela %02d" % (queue + 1)
	if state.queues[queue].is_empty():
		return [title, "Sem alunos neste ponto"]
	var student: Dictionary = state.students[state.queues[queue][0]]
	var kit: String = state.catalog.name_of(student.kit).replace("Kit de Preparação ENADE", "Kit ENADE")
	if not student.get("ready_for_delivery", false):
		return [title + " · " + kit, "Aguarde o primeiro aluno chegar"]
	if state.hands[player] == student.kit:
		return [game.action_hint("interagir", player) + " · Entregar " + kit, title + " · Primeiro da fila"]
	if game.delivery_visuals[queue].display_state() == "ACOLHER":
		return [game.action_hint("encaminhar", player) + " · Acolher", title + " · Pedido: " + kit]
	var advice := "Leve o kit até a janela" if state.hands[player].is_empty() else "Item diferente · confira o pedido"
	return [title + " · Pedido: " + kit, advice]

static func draw_student(board: Node2D, canvas: CanvasItem, student: Dictionary, actor: Node2D) -> void:
	var game = board.game
	var state = game.round_state
	var r := student_rect(actor.position)
	if r.position.y < 129 or r.position.x < 4 or r.end.x > 1148:
		return
	var ratio := clampf(student.patience / float(student.get("patience_limit", state.phase.patience)), 0.0, 1.0)
	var colorblind: bool = game.store.options.colorblind
	var bar := Color("287c57") if not colorblind else Color("206d99")
	if ratio < 0.40:
		bar = Color("aa650e")
	var critical: bool = student.waiting and ratio <= state.critical_fraction
	if critical:
		bar = Color("ab4637") if not colorblind else Color("934376")
	var head: bool = not state.queues[student.queue].is_empty() and state.queues[student.queue][0] == student.id
	var edge := bar if critical else (Color("c88b2e") if head else Color("7d6f5d"))
	if head:
		var foot := actor.position + Vector2(0, 4)
		canvas.draw_arc(foot, 23, 0, TAU, 40, GOLD, 3, true)
		var marker := foot + Vector2(-20, 9)
		canvas.draw_circle(marker, 10, PAPER, true, -1.0, true)
		canvas.draw_circle(marker, 8.5, GOLD, true, -1.0, true)
		centered(board, canvas, "1º", Rect2(marker - Vector2(10, 0), Vector2(20, 1)), marker.y + 3, 8, INK)
	plate(canvas, Rect2(r.position + Vector2(1, 3), r.size), Color(0.04, 0.07, 0.11, 0.34), Color.TRANSPARENT, 8, 0)
	plate(canvas, r, PAPER, edge, 8, 2)
	var tail := Vector2(r.get_center().x, r.end.y - 1)
	canvas.draw_colored_polygon(PackedVector2Array([tail - Vector2(6, 0), tail + Vector2(6, 0), tail + Vector2(0, 5)]), PAPER)
	canvas.draw_polyline(PackedVector2Array([tail - Vector2(6, 0), tail + Vector2(0, 5), tail + Vector2(6, 0)]), edge, 1.4, true)
	board.image(canvas, student.kit, Rect2(r.position + Vector2(11, 1), Vector2(30, 30)))
	if student.waiting:
		var rail := Rect2(r.position + Vector2(6, 32), Vector2(40, 5))
		canvas.draw_rect(rail, Color("d4c39e"))
		canvas.draw_rect(Rect2(rail.position, Vector2(rail.size.x * ratio, rail.size.y)), bar)
		var seconds := ceili(student.patience / state.rate(student))
		centered(board, canvas, "%ds" % seconds, r.grow(-3), r.end.y - 4, 10, INK)
	else:
		for i in 3:
			canvas.draw_circle(Vector2(r.get_center().x + (i - 1) * 6, r.end.y - 11), 1.8, INK, true, -1.0, true)
	# ALU-06: o topo da min-heap recebe a seta de urgência, sem alterar a ordem FIFO.
	if student.waiting and state.heap.peek() == student.id:
		var tip := Vector2(r.get_center().x, r.position.y - 2)
		var arrow := PackedVector2Array([tip, tip + Vector2(-7, -9), tip + Vector2(7, -9)])
		canvas.draw_colored_polygon(arrow, bar)
		canvas.draw_polyline(PackedVector2Array([arrow[0], arrow[1], arrow[2], arrow[0]]), INK, 1.2, true)
	if student.anxious or critical:
		var mark := r.position + Vector2(43, 8)
		canvas.draw_circle(mark, 7, PAPER, true, -1.0, true)
		canvas.draw_circle(mark, 5.8, bar if critical else Color("9a601c"), true, -1.0, true)
		centered(board, canvas, "!" if critical else "~", Rect2(mark - Vector2(6, 0), Vector2(12, 1)), mark.y + 3, 7, PAPER)
