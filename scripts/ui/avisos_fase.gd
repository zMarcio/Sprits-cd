extends RefCounted
## Avisos de ambiente independentes do resultado de cada interação.
const UI = preload("res://scripts/ui/atendimento_hud.gd")
const RIVAL = preload("res://personagens/04_veterano/frente_parado.tres")
const WIND = preload("res://assets/gameplay/interface/vento_aracati.png")

static func draw(board: Node2D, canvas: CanvasItem) -> void:
	var game = board.game
	var wind_text := ""
	var rival_text := ""
	if game.wind_elapsed >= 0:
		wind_text = "Vento para %s" % String(board.direction_name(game.wind_direction)).to_lower()
		if game.wind_elapsed >= 1 and game.wind_elapsed < 3:
			wind_text += " · vira para %s em %.1fs" % [String(board.direction_name(game.wind_next)).to_lower(), 3.0 - game.wind_elapsed]
	elif game.wind_due <= 2:
		wind_text = "Rajada em %.1fs · %s" % [game.wind_due, String(board.direction_name(game.wind_direction)).to_lower()]
	if game.rival_notice_time > 0:
		rival_text = game.rival_notice
	elif game.rival_target >= 0:
		rival_text = "Veterano no campus · afaste pelo balcão"
	elif game.rival_away > 0:
		rival_text = "Veterano afastado por %.0fs" % ceilf(game.rival_away)
	var entrance := 0.0
	if game.rival_notice_time > 0 and not game.store.options.reduced:
		entrance = -5.0 * (1.0 - smoothstep(0.0, 0.22, 4.5 - float(game.rival_notice_time)))
	if not wind_text.is_empty() and not rival_text.is_empty():
		_banner(board, canvas, Rect2(117, 87, 453, 39), WIND, wind_text, Color("8ce6f6"), Color("143c5b"))
		_banner(board, canvas, Rect2(581, 87 + entrance, 454, 39), RIVAL, rival_text, UI.GOLD, Color("4e321e"))
	elif not wind_text.is_empty():
		_banner(board, canvas, Rect2(283, 87, 586, 39), WIND, wind_text, Color("8ce6f6"), Color("143c5b"))
	elif not rival_text.is_empty():
		_banner(board, canvas, Rect2(283, 87 + entrance, 586, 39), RIVAL, rival_text, UI.GOLD, Color("4e321e"))

static func _banner(board: Node2D, canvas: CanvasItem, rect: Rect2, icon: Texture2D, value: String, accent: Color, face: Color) -> void:
	UI.plate(canvas, Rect2(rect.position + Vector2(0, 4), rect.size), Color(0, 0, 0, 0.35), Color.TRANSPARENT, 17, 0)
	UI.plate(canvas, rect, face, accent, 17)
	var center := rect.position + Vector2(25, 19)
	canvas.draw_circle(center, 12, accent.darkened(0.65), true, -1.0, true)
	if icon == RIVAL:
		var source := Rect2(0, 0, RIVAL.get_width(), RIVAL.get_height() * 0.44)
		canvas.draw_texture_rect_region(icon, Rect2(center - Vector2(10, 10), Vector2(20, 20)), source)
	else:
		canvas.draw_texture_rect(icon, Rect2(center - Vector2(11, 11), Vector2(22, 22)), false)
	var copy_rect := Rect2(rect.position + Vector2(48, 0), Vector2(rect.size.x - 61, rect.size.y))
	UI.centered(board, canvas, value, copy_rect, rect.position.y + 25, 13 if rect.size.x > 500 else 12, UI.PAPER)

static func feedback(board: Node2D, canvas: CanvasItem) -> void:
	var game = board.game
	var has_feedback: bool = game.feedback_time > 0 and game.feedback_kind not in ["wind", "rival"]
	var value: String = game.feedback if has_feedback else "MATERIAIS · LEVE UM ITEM POR VEZ"
	var tint := Color("8ce6f6")
	if has_feedback and game.feedback_kind == "error":
		tint = Color("ffb9da") if game.store.options.colorblind else Color("ffc09a")
	elif has_feedback and game.feedback_kind in ["goal", "correct", "health", "craft"]:
		tint = UI.GOLD
	var r := Rect2(220, 629, 712, 34) if has_feedback else Rect2(376, 629, 400, 34)
	UI.plate(canvas, Rect2(r.position + Vector2(0, 3), r.size), Color(0.02, 0.05, 0.08, 0.45), Color.TRANSPARENT, 11, 0)
	UI.plate(canvas, r, Color("0f2b3c"), tint, 11, 2)
	canvas.draw_circle(r.position + Vector2(16, 17), 4.0, tint, true, -1.0, true)
	UI.centered(board, canvas, value, Rect2(r.position + Vector2(26, 0), Vector2(r.size.x - 38, r.size.y)), r.position.y + 22, 11, Color("fff4d4"))
