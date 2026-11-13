extends RefCounted
## Arbitragem de intenções. Ordem de chegada dos eventos desempata timestamps iguais,
## sem prioridade fixa de P1. Quem está fora do alcance não reserva o item.
var _requests: Array[Dictionary] = []
var _sequence: int = 0

func submit(player: CharacterBody2D, target: Node2D, verb: String, timestamp: int) -> void:
	if not is_instance_valid(target) or not is_instance_valid(player):
		return
	if player.global_position.distance_to(target.global_position) > player.interaction_range:
		return
	_sequence += 1
	_requests.append({"player": player, "target": target, "verb": verb, "time": timestamp, "sequence": _sequence})

func flush() -> void:
	_requests.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.time < b.time if a.time != b.time else a.sequence < b.sequence)
	for request in _requests:
		var player = request.player
		var target = request.target
		if not is_instance_valid(player) or not is_instance_valid(target):
			continue
		if player.enabled and player.global_position.distance_to(target.global_position) <= player.interaction_range:
			if target.has_method("receive_intent"):
				target.receive_intent(player, request.verb)
	_requests.clear()

func clear() -> void:
	_requests.clear()
