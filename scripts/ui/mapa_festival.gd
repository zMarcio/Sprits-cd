extends Control
signal phase_requested(index: int)
signal action_requested(action: String)
const Visual = preload("res://scripts/ui/festival_estilo.gd")
const Screen = preload("res://scripts/ui/tela_festival.gd")
const Route = preload("res://scripts/ui/campus_rota.gd")
const Ticket = preload("res://scripts/ui/festival_bilhete.gd")
const Art = preload("res://scripts/ui/grafica_mapa.gd")
const StopButton = preload("res://scripts/ui/placa_parada.gd")
const NAMES := ["Biblioteca", "Parque", "Cultural", "Festival"]
const COLORS := [Color("84cbd8"), Color("9ed28c"), Color("f3a283"), Color("ffcf65")]
const TOPICS := ["Educação", "Saúde", "Cultura", "Saúde e Cultura"]
var phases: Array
var pins: Array
var unlocked: Array[int]
var progress: Dictionary
var options: Dictionary
var mode: String
var pending := false
var from_index := -1
var focus_index := 0
var canvas: Control
var route: Control
var places: Array[Button] = []
var place_labels: Array[Label] = []
var title_card: PanelContainer
var dossier_card: PanelContainer
var footer: HBoxContainer
var display_photo: TextureRect
var heading: Label
var status_label: Label
var facts: Label
var reward: TextureRect
var reward_caption: Label
var enter: Button
var album_button: Button
var factor := 1.0

func _ready() -> void:
	factor = float(options.get("scale", 1.0))
	focus_index = unlocked.back()
	var fill := ColorRect.new()
	fill.color = Visual.INK
	add_child(fill)
	fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas = Control.new()
	canvas.size = Vector2(1152, 720)
	add_child(canvas)
	route = Route.new()
	route.size = Screen.SIZE
	route.unlocked = unlocked
	route.reduced = options.get("reduced", false)
	route.reached = from_index if from_index in unlocked else focus_index
	canvas.add_child(route)
	_header()
	_dossier()
	for i in phases.size():
		_add_stop(i)
	_footer()
	_fit()
	get_viewport().size_changed.connect(_fit)
	places[focus_index].grab_focus()

func _header() -> void:
	var banner := Ticket.new()
	banner.paper = false
	banner.position = Vector2(24, 20)
	banner.size = Vector2(458, 103)
	canvas.add_child(banner)
	title_card = banner
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	banner.add_child(column)
	var title := Visual.label("Caminhos do Festival", 25, Visual.PAPER, minf(factor, 1.30))
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	column.add_child(title)
	var total := 0
	for record in progress.values():
		if record.get("passed", false):
			total += 1
	var collected := Visual.label("%s  ·  %d/%d pins conquistados" % ["Tranquilo" if mode == "tranquilo" else "Normal", total, phases.size()], 14, Visual.GOLD, factor)
	collected.autowrap_mode = TextServer.AUTOWRAP_OFF
	column.add_child(collected)

func _dossier() -> void:
	var panel := Ticket.new()
	panel.position = Vector2(878, 20)
	panel.size = Vector2(252, 608)
	canvas.add_child(panel)
	dossier_card = panel
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 10)
	scroll.add_child(column)
	display_photo = TextureRect.new()
	display_photo.custom_minimum_size.y = 118
	display_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	column.add_child(display_photo)
	status_label = Visual.label("", 13, Visual.INK, factor)
	column.add_child(status_label)
	heading = Visual.label("", 24, Visual.INK, factor)
	column.add_child(heading)
	facts = Visual.label("", 15, Visual.INK, factor)
	column.add_child(facts)
	reward = TextureRect.new()
	reward.custom_minimum_size = Vector2(64, 64)
	reward.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	reward.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	column.add_child(reward)
	reward_caption = Visual.label("", 14, Visual.INK, factor)
	reward_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(reward_caption)

func _add_stop(index: int) -> void:
	var stop := StopButton.new()
	var position_on_map: Vector2 = Route.STOPS[index]
	var open := index in unlocked
	var passed: bool = progress.get(str(index), {}).get("passed", false)
	stop.name = "Parada%d" % index
	stop.position = position_on_map - Vector2(39, 29)
	stop.size = Vector2(78, 59)
	stop.landmark = index
	stop.available = open
	stop.completed = passed
	stop.accent = COLORS[index]
	stop.tooltip_text = "%d · %s · %s" % [index + 1, phases[index].name, "Concluída" if passed else ("Disponível" if open else "Bloqueada")]
	stop.accessibility_name = stop.tooltip_text
	stop.focus_entered.connect(_select.bind(index))
	stop.pressed.connect(func(): _select(index))
	canvas.add_child(stop)
	places.append(stop)
	var label := Visual.label(NAMES[index] + (" · Fechada" if not open else ""), 14, Visual.PAPER, minf(factor, 1.25))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = position_on_map + Vector2(-93, 36)
	label.size = Vector2(186, 30)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_constant_override("outline_size", 9)
	label.add_theme_color_override("font_outline_color", Visual.INK)
	canvas.add_child(label)
	place_labels.append(label)

func _footer() -> void:
	for i in places.size():
		places[i].focus_neighbor_left = places[posmod(i - 1, places.size())].get_path()
		places[i].focus_neighbor_right = places[(i + 1) % places.size()].get_path()
	var row := HBoxContainer.new()
	row.position = Vector2(24, 650)
	row.size = Vector2(1106, 54)
	row.add_theme_constant_override("separation", 10)
	canvas.add_child(row)
	footer = row
	for item in [["Preparação", "back", "back", Color("91cfdf")], ["Álbum", "album", "book", Color("e8bb6b")], ["Opções", "options", "options", Color("b9c9df")]]:
		var button := _ticket_action(item[0], item[2], item[3])
		button.pressed.connect(action_requested.emit.bind(item[1]))
		row.add_child(button)
		if item[1] == "album":
			album_button = button
	if pending:
		var save := _ticket_action("Salvar novamente", "save", Color("e8bb6b"))
		save.pressed.connect(action_requested.emit.bind("save"))
		row.add_child(save)
	var space := Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(space)
	enter = _ticket_action("Entrar na fase", "book", Art.GOLD, true)
	enter.custom_minimum_size.x = 252
	enter.pressed.connect(func(): phase_requested.emit(focus_index))
	row.add_child(enter)
	for i in places.size():
		places[i].focus_neighbor_bottom = (enter if i in unlocked else album_button).get_path()

func _ticket_action(caption: String, icon: String, color: Color, primary := false) -> Button:
	return Visual.button(caption, minf(factor, 1.30), primary, icon, color)

func _select(index: int) -> void:
	focus_index = index
	for i in places.size():
		places[i].set_selected(i == index)
	var phase: Dictionary = phases[index]
	var record: Dictionary = progress.get(str(index), {})
	var passed: bool = record.get("passed", false)
	var open := index in unlocked
	status_label.text = "%02d  ·  %s" % [index + 1, "CONCLUÍDA" if passed else ("DISPONÍVEL" if open else "BLOQUEADA")]
	heading.text = phase.name
	display_photo.texture = load(phase.background)
	facts.text = "%s\nMeta: %d pontos\n%s" % [TOPICS[index], phase.goal, "Sem cronômetro" if mode == "tranquilo" else "%d minutos" % (int(phase.duration) / 60)]
	if open:
		if record.has("best"):
			facts.text += "\nRecorde: %d pontos" % record.best
		route.walk_to(index)
	else:
		facts.text += "\n\nConclua %s para abrir esta parada." % phases[index - 1].name
	reward.texture = load("res://assets/ui/pins/%s_%s.png" % [phase.pin, "completo" if passed else "vazio"])
	reward_caption.text = ("Pin conquistado" if passed else "Pin da parada") + "\n" + str(pins[index].title)
	enter.disabled = not open
	enter.text = "Fase bloqueada" if not open else ("Repetir fase" if passed else "Entrar na fase")
	enter.pictogram = Art.TARGET_ICONS[index]
	enter.queue_redraw()
	enter.focus_neighbor_top = places[index].get_path()
	album_button.focus_neighbor_top = places[index].get_path()

func _fit() -> void:
	if not is_inside_tree():
		return
	size = get_viewport_rect().size
	var ratio := minf(size.x / Screen.SIZE.x, size.y / Screen.SIZE.y)
	var frame := Screen.design_area(size, ratio)
	canvas.scale = Vector2.ONE * ratio
	canvas.position = -frame.position * ratio

	# Aproximação uniforme em 16:9. Em proporções extremas, limita o corte do mapa.
	var stretch := frame.size / Screen.SIZE
	var cover := minf(maxf(stretch.x, stretch.y), 1.16)
	route.scale = Vector2(maxf(stretch.x, cover), maxf(stretch.y, cover))
	route.position = frame.get_center() - Screen.SIZE * route.scale * 0.5
	route.avatar.scale = Vector2.ONE * (0.18 * minf(route.scale.x, route.scale.y)) / route.scale
	for i in places.size():
		var point: Vector2 = route.position + Route.STOPS[i] * route.scale
		places[i].position = point - places[i].size * 0.5
		place_labels[i].position = point + Vector2(-93, 36)

	title_card.position = frame.position + Vector2(24, 20)
	dossier_card.position = Vector2(frame.end.x - 274, frame.position.y + 20)
	dossier_card.size.y = frame.size.y - 112
	footer.position = Vector2(frame.position.x + 24, frame.end.y - 70)
	footer.size.x = frame.size.x - 46
