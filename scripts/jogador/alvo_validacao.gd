extends Node2D
## Fixture da Spec 1: item único para observar alcance/concorrência.
## Não representa montagem, pedidos ou entrega da Spec 2.
signal changed(message: String)
var available := true
var intent_count := 0
var texture: Texture2D = preload("res://assets/gameplay/componentes/bloco_anotacoes.png")

func _draw() -> void:
	draw_circle(Vector2.ZERO, 76, Color(0.3, 0.8, 0.8, 0.08))
	draw_arc(Vector2.ZERO, 76, 0, TAU, 64, Color(0.3, 0.8, 0.8, 0.35), 1)
	if available:
		draw_texture_rect(texture, Rect2(-20, -35, 40, 40), false)

func receive_intent(player: CharacterBody2D, verb: String) -> void:
	intent_count += 1
	if verb == "interagir" and available and player.held_item.is_empty():
		available = false
		player.held_item = "bloco_teste"
		changed.emit("P%d pegou o item de teste. Q / Shift direito: devolver." % player.player_id)
	elif verb == "descartar" and not player.held_item.is_empty() and not available:
		player.held_item = ""
		available = true
		changed.emit("P%d devolveu o item. Disponível para nova disputa." % player.player_id)
	elif verb == "encaminhar":
		changed.emit("P%d: intenção de encaminhar recebida (Saúde virá em outra spec)." % player.player_id)
	else:
		changed.emit("P%d: ação recebida, sem transferência de item." % player.player_id)
	queue_redraw()
