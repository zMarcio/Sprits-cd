extends RefCounted
## Canais independentes; -1 significa teclado, demais valores são IDs de gamepad.
const PREFIX := "jogador_%d_%s"
const ACTIONS := ["esquerda", "direita", "cima", "baixo", "interagir", "descartar", "encaminhar"]

static func action(player_id: int, verb: String) -> String:
	return PREFIX % [player_id, verb]

static func configure(player_id: int, device: int = -1) -> void:
	var keys := [KEY_A, KEY_D, KEY_W, KEY_S, KEY_E, KEY_Q, KEY_SPACE] if player_id == 1 else [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_ENTER, KEY_SHIFT, KEY_CTRL]
	for i in ACTIONS.size():
		var name := action(player_id, ACTIONS[i])
		if not InputMap.has_action(name):
			InputMap.add_action(name, 0.2)
		InputMap.action_erase_events(name)
		if device < 0:
			var key := InputEventKey.new()
			key.physical_keycode = keys[i]
			if player_id == 2 and i >= 5:
				key.location = KEY_LOCATION_RIGHT
			InputMap.action_add_event(name, key)
		elif i < 4:
			var motion := InputEventJoypadMotion.new()
			motion.device = device
			motion.axis = JOY_AXIS_LEFT_X if i < 2 else JOY_AXIS_LEFT_Y
			motion.axis_value = -1.0 if i == 0 or i == 2 else 1.0
			InputMap.action_add_event(name, motion)
			var dpad := InputEventJoypadButton.new()
			dpad.device = device
			dpad.button_index = [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN][i]
			InputMap.action_add_event(name, dpad)
		else:
			var button := InputEventJoypadButton.new()
			button.device = device
			button.button_index = [JOY_BUTTON_A, JOY_BUTTON_X, JOY_BUTTON_Y][i - 4]
			InputMap.action_add_event(name, button)

static func keyboard_map(bindings: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for player in [1,2]:
		var keys := [KEY_A, KEY_D, KEY_W, KEY_S, KEY_E, KEY_Q, KEY_SPACE] if player == 1 else [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_ENTER, KEY_SHIFT, KEY_CTRL]
		for i in ACTIONS.size():
			var id := "%d:%s" % [player,ACTIONS[i]]
			result[id] = {"key":keys[i],"location":KEY_LOCATION_RIGHT if player==2 and i>=5 else KEY_LOCATION_UNSPECIFIED}
			var custom = bindings.get(id)
			if custom is Dictionary and custom.get("key") is int and custom.key > 0:
				result[id] = {"key":custom.key,"location":int(custom.get("location",0))}
	return result

static func conflicts(bindings: Dictionary, devices: Array, cooperative: bool) -> Array[String]:
	var keys := keyboard_map(bindings)
	var used: Array = []
	var problems: Array[String] = []
	for player in (2 if cooperative else 1):
		if devices[player] >= 0:
			continue
		for verb in ACTIONS:
			var id := "%d:%s" % [player+1,verb]
			var event: Dictionary = keys[id]
			for previous in used:
				if previous.key==event.key and (previous.location==event.location or previous.location==0 or event.location==0):
					problems.append("Conflito: %s e %s usam %s." % [previous.id,id,OS.get_keycode_string(event.key)])
			used.append({"id":id,"key":event.key,"location":event.location})
	return problems
