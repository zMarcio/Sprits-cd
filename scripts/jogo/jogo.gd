extends Node2D
const Round = preload("res://scripts/jogo/rodada.gd")
const Save = preload("res://scripts/jogo/progresso.gd")
const Navigation = preload("res://scripts/jogo/astar.gd")
const StudentVisual = preload("res://scripts/jogo/aluno_visual.gd")
const Player = preload("res://scripts/jogador/calouro.gd")
const Controls = preload("res://scripts/jogador/controles.gd")
const Sound = preload("res://scripts/jogo/audio.gd")
const DeliveryVisual = preload("res://scripts/jogo/entrega_visual.gd")
const StockVisual = preload("res://scripts/jogo/estoque_visual.gd")
const TableVisual = preload("res://scripts/jogo/mesa_visual.gd")
const Board = preload("res://scripts/jogo/tabuleiro.gd")
const Layout = preload("res://scripts/jogo/campus_layout.gd")
const WORK := Layout.WORK
const SPOTS := Layout.SPOTS
const SPAWNS := Layout.SPAWNS
var phases: Array = []
var pins: Array = []
var tuning: Dictionary = {}
var store = Save.new()
var navigation = Navigation.new()
var round_state
var sound: Node
var board: Node2D
var world: Node2D
var campus_camera: Camera2D
var ui: CanvasLayer
var menus: Control
var hud: Control
var players: Array[CharacterBody2D] = []
var table_visuals: Array[Node2D] = []
var stock_visuals: Array[Node2D] = []
var delivery_visuals: Array[Node2D] = []
var actors: Dictionary = {}
var actor_pool: Array[Node2D] = []
var exiting: Array[Node2D] = []
var rival: Node2D
var rival_due := 0.0
var rival_away := 0.0
var rival_target := -1
var wind_due := 25.0
var wind_elapsed := -1.0
var wind_direction := Vector2.RIGHT
var wind_next := Vector2.LEFT
var wind_cycle := 0
var screen := "menu"
var screen_stack: Array[String] = []
var mode := "normal"
var selected_phase := 0
var selection: Array[int] = [0,0]
var holding: Dictionary = {}
var requests: Array[Dictionary] = []
var request_serial := 0
var capture_binding := ""
var input_error := ""
var binding_notice: Label
var feedback := ""
var feedback_time := 0.0
var menu_mode: OptionButton
var menu_appearance: OptionButton
var menu_coop: CheckButton
var menu_devices: Array[OptionButton] = []
var textures: Dictionary = {}
var scope_labels: Dictionary = {}
var frame_times: Array[float] = []
var menus_paused := false
var save_notice := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	phases = JSON.parse_string(FileAccess.get_file_as_string("res://data/fases.json"))
	pins = JSON.parse_string(FileAccess.get_file_as_string("res://data/pins.json"))
	tuning = JSON.parse_string(FileAccess.get_file_as_string("res://data/ajustes.json"))
	store.load_save()
	feedback = store.notice
	world = Node2D.new()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	world.y_sort_enabled = true
	campus_camera = Camera2D.new()
	campus_camera.position = Vector2(576,360)
	campus_camera.enabled = true
	world.add_child(campus_camera)
	add_child(world)
	board = Board.new()
	board.game = self
	add_child(board)
	move_child(board, 0)
	ui = CanvasLayer.new()
	add_child(ui)
	hud = Control.new()
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(func(): board.draw_hud(hud))
	ui.add_child(hud)
	menus = Control.new()
	menus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(menus)
	sound = Sound.new()
	add_child(sound)
	sound.apply(store.options)
	for id in [1,2]:
		Controls.configure(id)
	_apply_bindings()
	Input.joy_connection_changed.connect(_connection_changed)
	show_menu()

func icon(id: String) -> Texture2D:
	if not textures.has(id):
		if round_state != null and round_state.catalog.items.has(id):
			textures[id] = load(round_state.catalog.items[id].texture)
		elif ResourceLoader.exists(id):
			textures[id] = load(id)
	return textures.get(id, null)

func source_position(index: int) -> Vector2:
	return Layout.source_position(index,round_state.source_groups)
func table_position(index: int) -> Vector2:
	return Layout.table_position(index,SessaoJogador.cooperative)
func queue_position(queue: int, index: int) -> Vector2:
	return Layout.queue_position(queue,index)
func player_solids() -> Array[Rect2]:
	return Layout.solids(selected_phase,SessaoJogador.cooperative,round_state.source_groups)

func _label(text: String, font_size: int = 18) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	return label
func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 40
	button.pressed.connect(action)
	return button
func _clear_menu() -> void:
	capture_binding = ""
	for child in menus.get_children():
		menus.remove_child(child)
		child.queue_free()
func _page(title: String, subtitle: String = "") -> VBoxContainer:
	_clear_menu()
	var panel := PanelContainer.new()
	var scale_factor: float = store.options.scale
	panel.position = Vector2(176, 76)
	panel.size = Vector2(800, 594) / scale_factor
	panel.scale = Vector2.ONE * scale_factor
	var style := StyleBoxFlat.new()
	style.bg_color = Color("102c3a")
	style.border_color = Color("57a7a4")
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	menus.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(752, 552) / scale_factor
	panel.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 10)
	scroll.add_child(column)
	column.add_child(_label(title, 27))
	if not subtitle.is_empty():
		column.add_child(_label(subtitle,16))
	return column
func _first_button(control: Control) -> Control:
	if control is Button and not control.disabled and control.focus_mode != Control.FOCUS_NONE:
		return control
	for child in control.get_children():
		if child is Control:
			var found := _first_button(child)
			if found != null:
				return found
	return null
func _focus_first(column: Control) -> void:
	var button := _first_button(column)
	if button != null:
		button.grab_focus()

func show_menu() -> void:
	get_tree().paused = false
	sound.pause_audio(false)
	sound.stop_speech()
	screen = "menu"
	world.hide()
	for player in players:
		player.enabled = false
		player.reset_inputs()
	var column := _page("CAMINHOS DA UNIFOR", "O Desafio do Conhecimento · Festival da Saúde e Cultura")
	column.add_child(_label("Os ventos espalharam os materiais. Um calouro, muitos encontros e um festival para salvar.",18))
	column.add_child(_button("Jogar / Continuar", show_setup))
	column.add_child(_button("Álbum de pins culturais", func(): _open_screen("album")))
	column.add_child(_button("Opções e acessibilidade", func(): _open_screen("options")))
	column.add_child(_button("Sala de validação da Spec 1", func(): get_tree().change_scene_to_file("res://scenes/validacao/spec_01.tscn")))
	column.add_child(_label("Protótipo integrado · Godot 4 · individual ou cooperativo local\nDiálogos em texto; áudio instrumental original de protótipo.",14))
	if not store.notice.is_empty():
		column.add_child(_label(store.notice,16))
	if store.pending:
		column.add_child(_button("Tentar salvar novamente", _retry_save))
	_focus_first(column)

func show_setup() -> void:
	screen = "setup"
	var column := _page("Preparar o festival", "Escolha o modo e os protagonistas. No cooperativo, a missão é compartilhada.")
	menu_mode = OptionButton.new()
	menu_mode.add_item("Normal · tempo limitado")
	menu_mode.add_item("Tranquilo · sem limite de tempo, paciência mais lenta")
	menu_mode.select(1 if mode == "tranquilo" else 0)
	column.add_child(menu_mode)
	menu_coop = CheckButton.new()
	menu_coop.text = "Cooperativo local (dois jogadores)"
	menu_coop.button_pressed = SessaoJogador.cooperative
	column.add_child(menu_coop)
	menu_appearance = OptionButton.new()
	menu_appearance.add_item("P1: menino · P2: menina")
	menu_appearance.add_item("P1: menina · P2: menino")
	menu_appearance.select(0 if SessaoJogador.p1_appearance == "menino" else 1)
	column.add_child(menu_appearance)
	menu_devices.clear()
	for i in 2:
		column.add_child(_label("Controle do P%d" % (i+1),16))
		var picker := OptionButton.new()
		picker.add_item("Teclado — " + ("WASD" if i == 0 else "setas"),0)
		for device in Input.get_connected_joypads():
			picker.add_item("Gamepad %d — %s" % [device+1,Input.get_joy_name(device)],device+1)
		var found := picker.get_item_index(SessaoJogador.devices[i]+1)
		picker.select(maxi(0,found))
		menu_devices.append(picker)
		column.add_child(picker)
	column.add_child(_button("Escolher fase", func():
		var devices: Array[int] = [menu_devices[0].get_selected_id()-1,menu_devices[1].get_selected_id()-1]
		if menu_coop.button_pressed and devices[0] >= 0 and devices[0] == devices[1]:
			feedback = "Use gamepads diferentes para os dois jogadores."
			column.add_child(_label(feedback,16))
			return
		var conflicts := Controls.conflicts(store.options.bindings,devices,menu_coop.button_pressed)
		if not conflicts.is_empty():
			column.add_child(_label("\n".join(conflicts)+" Ajuste as teclas nas opções antes de escolher a fase.",16))
			return
		mode = "tranquilo" if menu_mode.selected == 1 else "normal"
		SessaoJogador.cooperative = menu_coop.button_pressed
		SessaoJogador.devices = devices
		SessaoJogador.p1_appearance = "menino" if menu_appearance.selected == 0 else "menina"
		if SessaoJogador.save_appearance() != OK:
			store.notice = "A aparência ficará salva apenas nesta sessão."
		show_map()))
	column.add_child(_button("Ajustar teclas nas opções",func():_open_screen("options")))
	column.add_child(_button("Voltar", show_menu))
	_focus_first(column)

func show_map() -> void:
	get_tree().paused = false
	sound.pause_audio(false)
	sound.stop_speech()
	screen = "map"
	world.hide()
	for player in players:
		player.enabled = false
		player.reset_inputs()
	var column := _page("CAMINHOS DO FESTIVAL", "Modo %s · conclua uma fase para liberar a próxima. Pins e recordes são separados por modo." % mode)
	for i in phases.size():
		var passed: bool = store.is_passed(mode,i)
		var record: int = store.progress[mode].get(str(i),{}).get("best",0)
		var row := HBoxContainer.new()
		column.add_child(row)
		var pin := TextureRect.new()
		pin.texture = load("res://assets/ui/pins/%s_%s.png" % [phases[i].pin,"completo" if passed else "vazio"])
		pin.custom_minimum_size = Vector2(52,52)
		pin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(pin)
		var button := _button("%d · %s%s\n%s\nRecorde: %d   ·   Meta: %d" % [i+1,phases[i].name,"  ✓" if passed else "",phase_scope_label(i),record,phases[i].goal], start_phase.bind(i))
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.disabled = i not in store.unlocked(mode)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(button)
	column.add_child(_button("Álbum de pins",func(): _open_screen("album")))
	column.add_child(_button("Opções",func(): _open_screen("options")))
	column.add_child(_button("Voltar à seleção",show_setup))
	if store.pending:
		column.add_child(_button("Tentar salvar novamente", _retry_save))
	_focus_first(column)

func _clear_world() -> void:
	for child in world.get_children():
		if child == campus_camera:
			continue
		world.remove_child(child)
		child.queue_free()
	players.clear()
	table_visuals.clear()
	stock_visuals.clear()
	delivery_visuals.clear()
	actors.clear()
	actor_pool.clear()
	exiting.clear()
	rival = null
	holding.clear()
	requests.clear()

func _solid(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	body.collision_layer = 1
	body.collision_mask = 2
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collider.shape = shape
	body.add_child(collider)
	world.add_child(body)

func start_phase(index: int) -> void:
	if index not in store.unlocked(mode):
		return
	if not _apply_bindings():
		var error_page := _page("Revise os controles",input_error)
		error_page.add_child(_button("Ajustar teclas",func():_open_screen("options")))
		error_page.add_child(_button("Voltar à seleção",show_setup))
		_focus_first(error_page)
		return
	scope_labels.erase(index)
	selected_phase = index
	get_tree().paused = false
	_clear_world()
	world.show()
	round_state = Round.new()
	round_state.setup(phases[index],mode == "tranquilo",SessaoJogador.cooperative)
	round_state.event.connect(_event)
	round_state.delivery_accepted.connect(_delivery_accepted)
	round_state.ended.connect(func(): call_deferred("show_result"))
	if not round_state.catalog.errors.is_empty():
		screen = "configuration_error"
		world.hide()
		var column := _page("Configuração inválida","\n".join(round_state.catalog.errors))
		column.add_child(_button("Voltar",show_menu))
		return
	navigation.region = Rect2i(-5,-5,82,50)
	navigation.configure([WORK])
	for rect in player_solids():_solid(rect)
	for queue in 3:
		var delivery := DeliveryVisual.new()
		delivery.game = self
		delivery.queue_index = queue
		delivery.position = Layout.delivery_position(queue)
		world.add_child(delivery)
		delivery_visuals.append(delivery)
	for i in round_state.source_groups.size():
		var stock := StockVisual.new()
		stock.game = self
		stock.stock_index = i
		stock.position = Layout.stock_position(i,round_state.source_groups.size())
		world.add_child(stock)
		stock_visuals.append(stock)
	for i in round_state.tables.size():
		var visual := TableVisual.new()
		visual.game = self
		visual.table_index = i
		visual.position = table_position(i)
		world.add_child(visual)
		table_visuals.append(visual)
	for i in (2 if SessaoJogador.cooperative else 1):
		Controls.configure(i+1,SessaoJogador.devices[i])
		var player := Player.new()
		player.player_id = i+1
		player.appearance = SessaoJogador.appearance_for(i+1)
		player.position = Vector2(520+i*112,514)
		player.topdown_view = true
		player.enabled = false
		player.reduced_effects = store.options.reduced
		player.action_requested.connect(_action_pressed)
		player.action_released.connect(_action_released)
		world.add_child(player)
		players.append(player)
	_apply_bindings()
	rival = _new_actor()
	rival.configure(-1,"rival",false)
	rival.position = Vector2(-64,256)
	rival_due = round_state.rng.randf_range(phases[index].rival_interval[0],phases[index].rival_interval[1])
	rival_away = 0
	rival_target = -1
	wind_due = round_state.rng.randf_range(20,30)
	wind_elapsed = -1
	wind_cycle = 0
	_choose_wind()
	selection = [0,0]
	screen = "intro"
	var text := "O Chanceler lhe entrega uma missão: ajudar a organizar o Festival da Saúde e Cultura. Os Ventos do Aracati espalharam os materiais!\n\n" if index == 0 else ""
	text += ("Vocês já podem ajudar os colegas. " if players.size()==2 else "Você pode ajudar os colegas. ") + phases[index].tip
	var column := _page("Chanceler · " + phases[index].name,text)
	column.add_child(_label("Neste mapa: "+phase_scope_label(index)+". Pegue os materiais nas bancadas de estoque e junte-os na mesa de montagem.",16))
	var portrait := TextureRect.new()
	portrait.texture = load("res://personagens/03_chanceler/frente_parado.tres")
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(76,92)
	column.add_child(portrait)
	column.move_child(portrait,1)
	column.add_child(_label("Meta: %d pontos · %s\nUm item nas mãos. Toque interação para selecionar; segure para retirar da mesa.\nPadrão: P1 WASD / E / Q / Espaço; P2 setas / Enter / Shift dir. / Ctrl dir.\nGamepad: analógico / A / X / Y. Esc ou Start pausa. Teclas alteradas: veja Opções." % [phases[index].goal,"sem limite de tempo" if mode=="tranquilo" else "%d segundos" % phases[index].duration],16))
	column.add_child(_button("Começar / Pular fala",begin_round))
	column.add_child(_button("Voltar ao mapa",show_map))
	sound.say(["biblioteca","parque","cultura","festival"][index])
	_focus_first(column)

func begin_round() -> void:
	if not _apply_bindings():
		return
	sound.stop_speech()
	_clear_menu()
	screen = "playing"
	round_state.start()
	for player in players:
		player.enabled = true
	feedback = "Veja os pedidos. Pegue os componentes sobre as bancadas de estoque."
	feedback_time = 8
	_spawn_student()

func _new_actor() -> Node2D:
	var actor: Node2D
	if actor_pool.is_empty():
		actor = StudentVisual.new()
		world.add_child(actor)
	else:
		actor = actor_pool.pop_back()
	return actor

func _queue_for_spawn(spawn: Vector2) -> int:
	var candidates: Array = []
	var shortest := INF
	for i in 3:
		if round_state.queues[i].size() >= 5:
			continue
		var path := navigation.path(spawn,queue_position(i,0))
		if path.is_empty():
			continue
		var length: float = navigation.length_of(path)
		if length < shortest - 0.01:
			shortest = length
			candidates = [i]
		elif absf(length-shortest) < 0.01:
			candidates.append(i)
	if candidates.is_empty():
		return -1
	return candidates[round_state.rng.randi_range(0,candidates.size()-1)]

func _spawn_student() -> void:
	if not round_state.can_spawn():
		return
	var spawn: Vector2 = SPAWNS[round_state.rng.randi_range(0,SPAWNS.size()-1)]
	var queue := _queue_for_spawn(spawn)
	if queue < 0:
		feedback = "Nenhuma rota livre para os pontos. Chegadas suspensas."
		return
	var id: int = round_state.spawn(queue)
	if id < 0:
		return
	var student: Dictionary = round_state.students[id]
	var actor := _new_actor()
	actor.configure(id,student.profile,student.anxious)
	actor.position = spawn
	actor.reduced = store.options.reduced
	actors[id] = actor

func _sync_students(delta: float) -> void:
	for id in actors.keys():
		var actor: Node2D = actors[id]
		if not round_state.students.has(id):
			actor.departing = true
			actor.anxious = false
			var exit := Vector2(-64,144) if actor.position.x < 576 else Vector2(1216,144)
			actor.path = navigation.path(actor.position,exit)
			exiting.append(actor)
			actors.erase(id)
			continue
		var student: Dictionary = round_state.students[id]
		var index: int = round_state.queues[student.queue].find(id)
		var goal := queue_position(student.queue,index)
		if actor.destination != goal:
			actor.destination = goal
			actor.path = navigation.path(actor.position,goal)
		actor.reduced = store.options.reduced
		if actor.advance(delta) and actor.position.distance_to(goal) < 2:
			round_state.arrive(id)
	for actor in exiting.duplicate():
		if actor.advance(delta):
			actor.hide()
			exiting.erase(actor)
			actor_pool.append(actor)

func _nearest_target(player: CharacterBody2D) -> Dictionary:
	var targets: Array = []
	if is_instance_valid(rival) and rival_away <= 0 and rival_target >= 0 and player.position.distance_to(rival.position) <= 96:
		var proxy := Vector2(clampf(rival.position.x,WORK.position.x+32,WORK.end.x-32),clampf(rival.position.y,WORK.position.y+32,WORK.end.y-26))
		return {"kind":"rival","index":0,"position":proxy}
	for i in round_state.sources.size():
		targets.append({"kind":"source","index":i,"position":source_position(i)})
	for i in round_state.tables.size():
		targets.append({"kind":"table","index":i,"position":table_position(i)})
	for i in 3:
		targets.append({"kind":"delivery","index":i,"position":SPOTS[i]})
	var closest: Dictionary = {}
	var distance: float = player.interaction_range
	for target in targets:
		var current := player.position.distance_to(target.position)
		if current < distance:
			distance = current
			closest = target
	return closest

func _action_pressed(player: CharacterBody2D, verb: String, timestamp: int) -> void:
	if screen != "playing" or not round_state.active or get_tree().paused:
		return
	var target := _nearest_target(player)
	var id: int = player.player_id - 1
	if verb == "interagir" and not target.is_empty() and target.kind == "table" and round_state.hands[id].is_empty():
		var content: Array = round_state.table_items(target.index)
		var expected := "" if content.is_empty() else str(content[posmod(selection[id],content.size())])
		holding[id] = {"target":target,"elapsed":0.0,"expected":expected,"resolved":false,"time":timestamp}
		return
	_enqueue(player,verb,target,timestamp)

func _action_released(player: CharacterBody2D, verb: String, _timestamp: int) -> void:
	var id: int = player.player_id-1
	if verb != "interagir" or not holding.has(id):
		return
	var hold: Dictionary = holding[id]
	if not hold.resolved and screen=="playing" and not get_tree().paused:
		var content: Array = round_state.table_items(hold.target.index)
		if not content.is_empty():
			selection[id] = posmod(selection[id]+1,content.size())
	holding.erase(id)

func _enqueue(player: CharacterBody2D, verb: String, target: Dictionary, timestamp: int, expected: String = "") -> void:
	request_serial += 1
	requests.append({"player":player,"verb":verb,"target":target,"time":timestamp,"serial":request_serial,"expected":expected})

func _flush_requests() -> void:
	requests.sort_custom(func(a,b):return a.time < b.time if a.time != b.time else a.serial < b.serial)
	for request in requests:
		if not round_state.active:
			break
		var player: CharacterBody2D = request.player
		var id: int = player.player_id-1
		var target: Dictionary = request.target
		if request.verb == "descartar":
			round_state.discard(id)
			continue
		if target.is_empty() or player.position.distance_to(target.position) > player.interaction_range:
			_event("error","Aproxime-se de uma fonte, mesa ou ponto de entrega.")
			continue
		if request.verb == "encaminhar":
			if target.kind == "delivery":
				round_state.refer(target.index)
			continue
		if request.verb == "retirar":
			round_state.take(id,target.index,request.expected)
			continue
		match target.kind:
			"source": round_state.collect(id,target.index)
			"table": round_state.deposit(id,target.index)
			"delivery":
				var had_item:bool=not round_state.hands[id].is_empty()
				var has_student:bool=not round_state.queues[target.index].is_empty()
				if not round_state.deliver(id,target.index):
					delivery_visuals[target.index].reject()
					if not had_item:_event("error","Leve um kit pronto até a janela de entrega.")
					elif not has_student:_event("error","Aguarde um aluno neste ponto de entrega.")
			"rival":
				if rival_away <= 0 and rival_target >= 0 and player.position.distance_to(rival.position) <= 96:
					rival_away = float(round_state.phase.rival_away)
					rival_target = -1
					rival.path = navigation.path(rival.position,Vector2(-64,648))
					_event("rival","Veterano afastado por %d segundos!" % rival_away)
	requests.clear()

func _choose_wind() -> void:
	var directions := [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]
	wind_direction = directions[round_state.rng.randi_range(0,3)]
	directions.erase(wind_direction)
	wind_next = directions[round_state.rng.randi_range(0,2)]
func _swap_components() -> void:
	var count: int = round_state.sources.size()
	if count >= 2:
		var a: int = round_state.rng.randi_range(0,count-1)
		var b: int = posmod(a + round_state.rng.randi_range(1,count-1), count)
		round_state.swap_sources(a,b)

func _update_wind(delta: float) -> void:
	if wind_elapsed < 0:
		wind_due -= delta
		if wind_due <= 0:
			wind_elapsed = 0
			wind_cycle += 1
			_swap_components()
			_event("wind","Rajada! Componentes mudaram de lugar; mesas preservadas.")
	else:
		var previous := wind_elapsed
		wind_elapsed += delta
		if previous < 3 and wind_elapsed >= 3:
			wind_direction = wind_next
		if wind_elapsed >= 6:
			wind_elapsed = -1
			wind_due = round_state.rng.randf_range(20,30)
			_choose_wind()
	for player in players:
		player.external_velocity = wind_direction * float(tuning.wind_force) if wind_elapsed >= 0 else Vector2.ZERO

func _update_rival(delta: float) -> void:
	if rival_away > 0:
		rival_away = maxf(0,rival_away-delta)
		rival.advance(delta)
		if rival_away <= 0:
			rival_due = round_state.rng.randf_range(round_state.phase.rival_interval[0],round_state.phase.rival_interval[1])
		return
	if rival_target < 0:
		rival_due -= delta
		if rival_due <= 0:
			rival_target = round_state.rng.randi_range(0,round_state.sources.size()-1)
			var destination := Vector2(source_position(rival_target).x,648)
			rival.path = navigation.path(rival.position,destination)
			if rival.path.is_empty():
				rival_target = -1
				rival_due = 5
				_event("error","Rota do veterano indisponível; tentativa adiada.")
	else:
		if rival.advance(delta):
			var other: int = posmod(rival_target+1,round_state.sources.size())
			round_state.swap_sources(rival_target,other)
			_event("rival","O veterano trocou dois componentes! Confira os ícones das fontes.")
			rival_target = -1
			rival_due = round_state.rng.randf_range(round_state.phase.rival_interval[0],round_state.phase.rival_interval[1])

func _physics_process(delta: float) -> void:
	if screen=="playing" and not get_tree().paused and round_state != null and round_state.active:
		_sync_students(delta)
		round_state.tick(delta)
		if round_state.active:
			for id in holding.keys():
				var hold: Dictionary = holding[id]
				if players[id].position.distance_to(hold.target.position) > players[id].interaction_range:
					holding.erase(id)
					continue
				hold.elapsed += delta
				if hold.elapsed >= float(tuning.table_hold_seconds) and not hold.resolved:
					hold.resolved = true
					_enqueue(players[id],"retirar",hold.target,hold.time,hold.expected)
			_flush_requests()
			if round_state.active:
				_spawn_student()
				_update_wind(delta)
				_update_rival(delta)
				for i in players.size():
					players[i].held_item = round_state.hands[i]
			feedback_time = maxf(0,feedback_time-delta)
			sound.intensity = clampf(float(round_state.students.size()) / round_state.phase.cap,0,1)
	for delivery in delivery_visuals:
		if screen=="playing" and not get_tree().paused:delivery.advance(delta)
		delivery.queue_redraw()
	for visual in table_visuals:
		visual.queue_redraw()
	for stock in stock_visuals:
		stock.queue_redraw()
	board.queue_redraw()
	hud.queue_redraw()

func _process(delta: float) -> void:
	if screen == "playing" and not get_tree().paused:
		frame_times.append(delta*1000)
		if frame_times.size() > 3600:
			frame_times.pop_front()

func _event(kind: String, text: String) -> void:
	feedback = text
	feedback_time = 5
	sound.play_effect(kind)

func _input(event: InputEvent) -> void:
	if not capture_binding.is_empty() and event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		if event.physical_keycode == KEY_ESCAPE:
			capture_binding = ""
			binding_notice.text = "Alteração cancelada."
			return
		var candidate: Dictionary = store.options.bindings.duplicate(true)
		candidate[capture_binding] = {"key":int(event.physical_keycode),"location":int(event.location)}
		var conflicts := Controls.conflicts(candidate,SessaoJogador.devices,SessaoJogador.cooperative)
		if not conflicts.is_empty():
			binding_notice.text = "\n".join(conflicts)+" Escolha outra tecla ou Esc."
			return
		store.options.bindings = candidate
		capture_binding = ""
		_apply_bindings()
		_save_options()
		show_options()
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_START):
		if screen=="playing":
			show_pause()
		elif screen=="pause":
			resume_round()
		elif screen in ["options","album","recipes"]:
			_back()
		get_viewport().set_input_as_handled()

func _connection_changed(device: int, connected: bool) -> void:
	if screen == "setup":
		show_setup()
	if not connected and device in SessaoJogador.devices and screen=="playing":
		show_pause()
		feedback = "Gamepad desconectado. Reconecte ou volte à seleção."

func show_pause() -> void:
	if round_state == null or not round_state.active:
		return
	get_tree().paused = true
	sound.pause_audio(true)
	screen = "pause"
	holding.clear()
	requests.clear()
	for player in players:
		player.reset_inputs()
	var column := _page("FESTIVAL EM PAUSA", "Tempo, paciência, ventos e veterano estão parados.")
	column.add_child(_button("Retomar",resume_round))
	column.add_child(_button("Opções e acessibilidade",func():_open_screen("options")))
	column.add_child(_button("Consultar receitas",func():_open_screen("recipes")))
	column.add_child(_button("Voltar ao mapa",_confirm_exit))
	column.add_child(_button("Menu principal",func():_confirm_exit(true)))
	_focus_first(column)

func resume_round() -> void:
	_clear_menu()
	screen = "playing"
	get_tree().paused = false
	sound.pause_audio(false)
	for player in players:
		player.reset_inputs()
		player.reduced_effects = store.options.reduced

func _confirm_exit(to_menu: bool = false) -> void:
	screen = "confirm"
	var column := _page("Sair desta rodada?", "Somente esta tentativa será perdida. Pins, desbloqueios e recordes anteriores permanecem. Ao voltar, a fase começa do início.")
	column.add_child(_button("Continuar jogando",show_pause))
	column.add_child(_button("Sair sem concluir",func():
		round_state.active = false
		for player in players:
			player.enabled = false
		if to_menu:
			show_menu()
		else:
			show_map()))
	_focus_first(column)

func show_result() -> void:
	if round_state == null or round_state.active:
		return
	get_tree().paused = false
	sound.pause_audio(false)
	for player in players:
		player.enabled = false
		player.external_velocity = Vector2.ZERO
	holding.clear()
	requests.clear()
	for actor in actors.values():
		actor.sprite.pause()
	if is_instance_valid(rival):
		rival.sprite.pause()
	screen = "result"
	var error: Error = store.complete(mode,selected_phase,round_state.points,round_state.passed)
	save_notice = "Progresso salvo." if error==OK else "Falha ao salvar: progresso mantido nesta sessão. Tente novamente antes de sair."
	var title := "PIN CONQUISTADO!" if round_state.passed else "VAMOS TENTAR NOVAMENTE?"
	var text := "%s\n%d pontos · meta %d\nAtendidos: %d · abandonos: %d · acolhidos: %d\nMaior sequência: %d · %s" % [phases[selected_phase].name,round_state.points,phases[selected_phase].goal,round_state.served,round_state.lost,round_state.referred,round_state.max_combo,save_notice]
	if selected_phase==3 and round_state.passed:
		title = "O FESTIVAL ACONTECEU!"
		text = "O veterano se junta à celebração. O campus, antes desconhecido, agora também é seu lugar.\n\n" + text
		sound.say("final")
	var column := _page(title,text)
	var pin := TextureRect.new()
	pin.texture = load("res://assets/ui/pins/%s_%s.png" % [phases[selected_phase].pin,"completo" if store.is_passed(mode,selected_phase) else "vazio"])
	pin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pin.custom_minimum_size = Vector2(96,96)
	column.add_child(pin)
	if round_state.passed and selected_phase<3:
		column.add_child(_button("Próxima fase", start_phase.bind(selected_phase+1)))
	column.add_child(_button("Repetir fase",start_phase.bind(selected_phase)))
	column.add_child(_button("Mapa",show_map))
	column.add_child(_button("Álbum cultural",func():_open_screen("album")))
	if error != OK:
		column.add_child(_button("Tentar salvar novamente",_retry_save))
	_focus_first(column)

func _retry_save() -> void:
	var result: Error = store.save()
	store.notice = "Progresso salvo." if result==OK else "A gravação ainda falhou. Progresso preservado nesta sessão."
	if screen=="result":
		# Reexibir sem alterar o resultado da partida.
		show_result()
	elif screen=="map":
		show_map()
	else:
		show_menu()

func _open_screen(destination: String) -> void:
	screen_stack.append(screen)
	match destination:
		"options": show_options()
		"album": show_album()
		"recipes": show_recipes()

func _back() -> void:
	var destination: String = "menu" if screen_stack.is_empty() else screen_stack.pop_back()
	match destination:
		"pause": show_pause()
		"map": show_map()
		"result": show_result()
		"setup": show_setup()
		_: show_menu()

func show_album() -> void:
	screen = "album"
	var column := _page("ÁLBUM CULTURAL", "Os pins são as próprias fichas. Conclua cada fase para preencher o seu pin. Modo: " + mode)
	for i in pins.size():
		var unlocked: bool = store.is_passed(mode,i)
		var image := TextureRect.new()
		image.texture = load("res://assets/ui/pins/%s_%s.png" % [phases[i].pin,"completo" if unlocked else "vazio"])
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size = Vector2(80,80)
		column.add_child(image)
		column.add_child(_label(pins[i].title if unlocked else "Pin não conquistado · " + phases[i].name,21))
		if unlocked:
			column.add_child(_label(pins[i].text,17))
			column.add_child(_label("Referência: " + pins[i].source,14))
			column.add_child(_label(pins[i].url,14))
	column.add_child(_button("Voltar",_back))
	_focus_first(column)

func show_recipes() -> void:
	screen = "recipes"
	var column := _page("RECEITAS DESTE MAPA", phase_scope_label(selected_phase)+"\nQualquer ordem. Uma receita por mesa; sem etapas intermediárias. Toque para selecionar, segure para retirar.")
	for recipe in round_state.available_recipes:
		var ingredients: Array = []
		for item in recipe.ingredients:
			ingredients.append(round_state.catalog.name_of(item))
		column.add_child(_label(recipe.name,20))
		column.add_child(_label(" + ".join(ingredients),16))
	column.add_child(_button("Voltar",_back))
	_focus_first(column)

func _save_options() -> void:
	sound.apply(store.options)
	if store.save() != OK:
		store.notice = "Opções aplicadas nesta sessão; falha ao gravar."

func show_options() -> void:
	screen = "options"
	var column := _page("OPÇÕES E ACESSIBILIDADE", "As preferências são compartilhadas entre os modos. Esc cancela uma captura de tecla.")
	var scale_picker := OptionButton.new()
	for text in ["Texto/interface: 100%","Texto/interface: 125%","Texto/interface: 150%"]:
		scale_picker.add_item(text)
	scale_picker.select(roundi((float(store.options.scale)-1)/0.25))
	scale_picker.item_selected.connect(func(index:int):
		store.options.scale = 1.0+index*0.25
		_save_options()
		show_options())
	column.add_child(scale_picker)
	for data in [["Paleta alternativa para daltonismo","colorblind"],["Reduzir efeitos e animações decorativas","reduced"]]:
		var toggle := CheckButton.new()
		toggle.text = data[0]
		toggle.button_pressed = store.options[data[1]]
		toggle.toggled.connect(func(value:bool):
			store.options[data[1]] = value
			_save_options())
		column.add_child(toggle)
	for data in [["Música","music"],["Efeitos","effects"],["Falas","dialogue"]]:
		column.add_child(_label(data[0],16))
		var slider := HSlider.new()
		slider.min_value = 0
		slider.max_value = 1
		slider.step = 0.05
		slider.value = store.options[data[1]]
		slider.custom_minimum_size.y = 24
		slider.value_changed.connect(func(value:float):
			store.options[data[1]] = value
			_save_options())
		column.add_child(slider)
	binding_notice = _label("Remapear teclado · conflitos são recusados para preservar controles independentes.",16)
	column.add_child(binding_notice)
	for player in [1,2]:
		for verb in Controls.ACTIONS:
			var text := "P%d / %s: " % [player,verb]
			for event in InputMap.action_get_events(Controls.action(player,verb)):
				if event is InputEventKey:
					var key_name: String = OS.get_keycode_string(event.physical_keycode)
					text += key_name.replace("Space","Espaço") + (" direito" if event.location == KEY_LOCATION_RIGHT else "") + " "
				elif event is InputEventJoypadMotion:
					text += "Analógico "
				elif event is InputEventJoypadButton:
					text += "Gamepad "
			column.add_child(_button(text,func():
				capture_binding = "%d:%s" % [player,verb]
				binding_notice.text = "Pressione a nova tecla para P%d / %s. Esc cancela." % [player,verb]))
	column.add_child(_button("Restaurar teclas padrão",func():
		store.options.bindings = {}
		for player in [1,2]:
			Controls.configure(player,SessaoJogador.devices[player-1])
		_save_options()
		show_options()))
	column.add_child(_button("Voltar",_back))
	_focus_first(column)

func _apply_bindings() -> bool:
	var previous_error := input_error
	var conflicts := Controls.conflicts(store.options.bindings,SessaoJogador.devices,SessaoJogador.cooperative)
	input_error = "\n".join(conflicts)
	if not conflicts.is_empty():
		store.notice = input_error + " Ajuste as teclas nas opções."
		return false
	if not previous_error.is_empty() and store.notice.begins_with(previous_error):
		store.notice = ""
	var keys := Controls.keyboard_map(store.options.bindings)
	for player in [1,2]:
		Controls.configure(player,SessaoJogador.devices[player-1])
		if SessaoJogador.devices[player-1] >= 0:
			continue
		for verb in Controls.ACTIONS:
			var data: Dictionary = keys["%d:%s" % [player,verb]]
			var action: String = Controls.action(player,verb)
			InputMap.action_erase_events(action)
			var event := InputEventKey.new()
			event.physical_keycode = data.key
			event.location = data.location
			InputMap.action_add_event(action,event)
	return true

func action_hint(verb: String, player_index: int = -1) -> String:
	var labels: Array[String] = []
	var keys := Controls.keyboard_map(store.options.bindings)
	for i in (range(2 if SessaoJogador.cooperative else 1) if player_index<0 else [player_index]):
		if SessaoJogador.devices[i] >= 0:
			labels.append({"interagir":"A","descartar":"X","encaminhar":"Y"}.get(verb,""))
		else:
			var entry: Dictionary = keys["%d:%s" % [i+1,verb]]
			var label := OS.get_keycode_string(entry.key).replace("Space","Espaço")
			if entry.location == KEY_LOCATION_RIGHT:
				label += " dir."
			labels.append(label)
	return " / ".join(labels)

func phase_scope_label(index: int) -> String:
	if scope_labels.has(index):return scope_labels[index]
	var catalog = Round.Catalog.new()
	var data:Dictionary=phases[index]
	if not catalog.validate_phase(data).is_empty():return "Revise o escopo desta fase"
	var names:Array=[]
	for profile in data.profiles:names.append(Round.Catalog.PROFILE_NAMES.get(profile,profile))
	var title:String="Todos os perfis" if names.size()==5 else " / ".join(names)
	scope_labels[index]="%s · %d materiais"%[title,catalog.components_for_recipes(catalog.recipes_for_phase(data)).size()]
	return scope_labels[index]

func _delivery_accepted(queue: int, kit: String) -> void:
	if queue>=0 and queue<delivery_visuals.size():delivery_visuals[queue].accept(kit)

func source_focuses() -> Dictionary:
	var result:Dictionary={}
	for i in players.size():
		var target:=_nearest_target(players[i])
		if target.get("kind","")=="source":result[i]=target.index
	return result
