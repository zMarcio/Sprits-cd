extends Node2D
## Sala dedicada à validação humana da Spec 1, não uma fase da campanha.
const Visual = preload("res://scripts/ui/festival_estilo.gd")
const Player = preload("res://scripts/jogador/calouro.gd")
const Controls = preload("res://scripts/jogador/controles.gd")
const Router = preload("res://scripts/jogador/interacoes.gd")
const Target = preload("res://scripts/jogador/alvo_validacao.gd")
var router = Router.new()
var players: Array[CharacterBody2D] = []
var world: Node2D
var interface: CanvasLayer
var setup_panel: PanelContainer
var pause_panel: PanelContainer
var appearance_picker: OptionButton
var mode_picker: OptionButton
var device_pickers: Array[OptionButton] = []
var feedback: Label
var status: Label
var clock: Label
var dialog: Label
var target: Node2D
var elapsed := 0.0
var started := false
var round_active := false
var room_number := 1
var _startup_error := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	world = Node2D.new()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	world.y_sort_enabled = true
	add_child(world)
	interface = CanvasLayer.new()
	add_child(interface)
	_build_interface()
	_build_setup()
	Input.joy_connection_changed.connect(_device_changed)
	_refresh_devices()
	queue_redraw()

func _label(text: String, size: int = 18) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", Visual.Type.DISPLAY if size >= 20 else Visual.Type.BODY)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("e6eeee"))
	return label

func _button(text: String, callback: Callable, icon := "back", primary := false) -> Button:
	var button := Visual.button(text, 0.92, primary, icon)
	button.custom_minimum_size.y = 41
	button.pressed.connect(callback)
	return button

func _panel(at: Vector2, dimensions: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = at
	panel.size = dimensions
	var style := StyleBoxFlat.new()
	style.bg_color = Color("122b3b")
	style.border_color = Color("368594")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	interface.add_child(panel)
	return panel

func _build_interface() -> void:
	var title := _label("CAMINHOS DA UNIFOR", 28)
	title.position = Vector2(36, 22)
	interface.add_child(title)
	var subtitle := _label("Sala de demonstração  /  Movimento e cooperação", 15)
	subtitle.position = Vector2(36, 61)
	interface.add_child(subtitle)
	clock = _label("Tempo de teste: 0,0 s", 16)
	clock.position = Vector2(36, 94)
	interface.add_child(clock)
	dialog = _label("Escolha os protagonistas e os controles para começar.", 18)
	dialog.position = Vector2(36, 138)
	interface.add_child(dialog)
	var side := _panel(Vector2(838, 190), Vector2(284, 450))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	side.add_child(column)
	column.add_child(_label("COMO VALIDAR", 20))
	column.add_child(_label("P1: WASD · E / Q / Espaço\nP2: setas · Enter\nShift dir. / Ctrl dir.\n\nGamepad: analógico / direcional\nA: interagir · X: devolver\nY: encaminhar", 14))
	status = _label("", 14)
	column.add_child(status)
	column.add_child(_button("Pausa (Esc)", _toggle_pause, "pause"))
	column.add_child(_button("Reabrir sala", _reload_room, "retry"))
	column.add_child(_button("Alterar seleção", _return_to_setup, "options"))
	# As setas/Enter de P2 não podem navegar nos botões durante gameplay.
	for child in column.get_children():
		if child is Button:
			child.focus_mode = Control.FOCUS_NONE
	feedback = _label("Aguardando início.", 16)
	feedback.position = Vector2(36, 666)
	interface.add_child(feedback)

func _build_setup() -> void:
	setup_panel = _panel(Vector2(220, 180), Vector2(590, 430))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	setup_panel.add_child(column)
	column.add_child(_label("PREPARAR TESTE", 25))
	mode_picker = OptionButton.new()
	mode_picker.add_item("Individual")
	mode_picker.add_item("Cooperativo local")
	mode_picker.select(1 if SessaoJogador.cooperative else 0)
	mode_picker.item_selected.connect(func(_i: int): _update_setup())
	Visual.field(mode_picker)
	column.add_child(mode_picker)
	appearance_picker = OptionButton.new()
	appearance_picker.add_item("P1: menino")
	appearance_picker.add_item("P1: menina")
	appearance_picker.select(0 if SessaoJogador.p1_appearance == "menino" else 1)
	Visual.field(appearance_picker)
	column.add_child(appearance_picker)
	for i in 2:
		column.add_child(_label("Controle P%d" % (i + 1), 15))
		var picker := OptionButton.new()
		device_pickers.append(picker)
		Visual.field(picker)
		column.add_child(picker)
	column.add_child(_label("Na dupla, P2 recebe a aparência restante.\nConfirme a orientação antes de mover.", 15))
	column.add_child(_button("Preparar sala", _prepare_room, "play", true))
	mode_picker.grab_focus()

func _update_setup() -> void:
	if device_pickers.size() == 2:
		device_pickers[1].disabled = mode_picker.selected == 0

func _refresh_devices() -> void:
	for i in device_pickers.size():
		var picker := device_pickers[i]
		var previous := picker.get_selected_id() if picker.item_count else SessaoJogador.devices[i] + 1
		picker.clear()
		picker.add_item("Teclado — " + ("WASD" if i == 0 else "setas"), 0)
		for device in Input.get_connected_joypads():
			picker.add_item("Gamepad %d — %s" % [device + 1, Input.get_joy_name(device)], device + 1)
		var index := picker.get_item_index(previous)
		picker.select(maxi(index, 0))
	_update_setup()

func _device_changed(device: int, connected: bool) -> void:
	_refresh_devices()
	if not connected and started and device in SessaoJogador.devices:
		for player in players:
			player.reset_inputs()
		get_tree().paused = true
		_show_pause("Gamepad desconectado. Reconecte ou altere a seleção.")

func _prepare_room() -> void:
	var cooperative := mode_picker.selected == 1
	var devices: Array[int] = [device_pickers[0].get_selected_id() - 1, device_pickers[1].get_selected_id() - 1]
	if cooperative and devices[0] >= 0 and devices[0] == devices[1]:
		feedback.text = "Selecione gamepads diferentes ou use teclado para um dos jogadores."
		return
	SessaoJogador.cooperative = cooperative
	SessaoJogador.p1_appearance = "menino" if appearance_picker.selected == 0 else "menina"
	SessaoJogador.devices = devices
	_startup_error = "" if SessaoJogador.save_appearance() == OK else "Aparência mantida nesta sessão; não foi possível gravar a preferência."
	setup_panel.hide()
	_load_room()

func _solid(at: Vector2, dimensions: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = at + dimensions / 2
	body.collision_layer = 1
	body.collision_mask = 2
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	collider.shape = shape
	body.add_child(collider)
	world.add_child(body)

func _load_room() -> void:
	get_tree().paused = false
	if is_instance_valid(pause_panel):
		pause_panel.queue_free()
	for child in world.get_children():
		world.remove_child(child)
		child.queue_free()
	players.clear()
	router.clear()
	for rect in [Rect2(36, 190, 760, 12), Rect2(36, 628, 760, 12), Rect2(36, 190, 12, 450), Rect2(784, 190, 12, 450), Rect2(300, 250, 220, 60)]:
		_solid(rect.position, rect.size)
	target = Target.new()
	target.position = Vector2(416, 450)
	target.changed.connect(func(message: String): feedback.text = message)
	world.add_child(target)
	for i in (2 if SessaoJogador.cooperative else 1):
		Controls.configure(i + 1, SessaoJogador.devices[i])
		var player := Player.new()
		player.player_id = i + 1
		player.input_device = SessaoJogador.devices[i]
		player.appearance = SessaoJogador.appearance_for(i + 1)
		player.position = Vector2(350 + i * 130, 530)
		player.enabled = false
		player.action_requested.connect(_on_action)
		world.add_child(player)
		players.append(player)
	elapsed = 0.0
	started = true
	round_active = false
	dialog.text = "Chanceler: %s Teste os movimentos e pegue o bloco dentro do círculo." % ("Trabalhem juntos!" if players.size() == 2 else "Explore com calma!")
	feedback.text = "Confirme a orientação para começar. A sala ainda está parada. " + _startup_error
	_show_intro()

func _show_intro() -> void:
	pause_panel = _panel(Vector2(200, 315), Vector2(420, 160))
	var column := VBoxContainer.new()
	pause_panel.add_child(column)
	column.add_child(_label("Orientação pronta · sala %d" % room_number, 22))
	var begin := _button("Começar teste", func():
		pause_panel.queue_free()
		pause_panel = null
		round_active = true
		for player in players:
			player.enabled = true
		feedback.text = "Teste colisões, alcance, teclas independentes e pausa.")
	column.add_child(begin)
	begin.grab_focus()

func _on_action(player: CharacterBody2D, verb: String, timestamp: int) -> void:
	if round_active and not get_tree().paused:
		if player.position.distance_to(target.position) > player.interaction_range:
			feedback.text = "P%d: fora do alcance do item de teste." % player.player_id
		router.submit(player, target, verb, timestamp)

func _physics_process(delta: float) -> void:
	if round_active and not get_tree().paused:
		elapsed += delta
		router.flush()
	clock.text = "Tempo de teste: %.1f s" % elapsed
	var lines := ""
	for player in players:
		lines += "P%d · %s\nMãos: %s\n" % [player.player_id, player.appearance, "vazias" if player.held_item.is_empty() else "bloco de teste"]
	status.text = lines

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_START):
		_toggle_pause()
		get_viewport().set_input_as_handled()

func _toggle_pause() -> void:
	if not round_active:
		return
	get_tree().paused = not get_tree().paused
	for player in players:
		player.reset_inputs()
	router.clear()
	if get_tree().paused:
		_show_pause("PARTIDA PAUSADA")
	elif is_instance_valid(pause_panel):
		pause_panel.queue_free()
		pause_panel = null

func _show_pause(message: String) -> void:
	if is_instance_valid(pause_panel):
		pause_panel.queue_free()
	pause_panel = _panel(Vector2(190, 310), Vector2(460, 190))
	var column := VBoxContainer.new()
	pause_panel.add_child(column)
	column.add_child(_label(message, 16))
	var resume := _button("Retomar", _toggle_pause, "play", true)
	column.add_child(resume)
	column.add_child(_button("Alterar seleção", _return_to_setup, "options"))
	resume.grab_focus()

func _reload_room() -> void:
	if not started:
		return
	room_number += 1
	_load_room()

func _return_to_setup() -> void:
	get_tree().paused = false
	router.clear()
	started = false
	round_active = false
	if is_instance_valid(pause_panel):
		pause_panel.queue_free()
		pause_panel = null
	for player in players:
		player.enabled = false
		player.reset_inputs()
	setup_panel.show()
	mode_picker.grab_focus()

func _draw() -> void:
	draw_rect(Rect2(36, 190, 760, 450), Color("213e42"))
	for x in range(48, 784, 32):
		draw_line(Vector2(x, 202), Vector2(x, 628), Color(0.7, 0.9, 0.8, 0.06))
	for y in range(202, 628, 32):
		draw_line(Vector2(48, y), Vector2(784, y), Color(0.7, 0.9, 0.8, 0.06))
	for rect in [Rect2(36, 190, 760, 12), Rect2(36, 628, 760, 12), Rect2(36, 190, 12, 450), Rect2(784, 190, 12, 450)]:
		draw_rect(rect, Color("67928a"))
	draw_rect(Rect2(300, 250, 220, 60), Color("c49b64"))
	draw_rect(Rect2(308, 258, 204, 44), Color("e6c88d"))
