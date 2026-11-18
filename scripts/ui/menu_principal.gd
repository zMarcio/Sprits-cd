extends Control
signal action_requested(action: String)
const Screen = preload("res://scripts/ui/tela_festival.gd")
const Campus = preload("res://scripts/ui/menu_campus.gd")
const Visual = preload("res://scripts/ui/festival_estilo.gd")
const Emblem = preload("res://scripts/ui/menu_emblema.gd")
const INK := Color("142b50")
const PAPER := Color("fff6d9")
const Ticket = preload("res://scripts/ui/festival_bilhete.gd")
var options: Dictionary = {}
var notice := ""
var pending := false
var has_progress := false
var background_time := 0.0
var canvas: Control
var art: Control
var first: Button
var help: Control
var help_shade: ColorRect
var help_trigger: Button
var help_accept: Button
var help_card: PanelContainer
var controls: Array[Button] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	var fill := ColorRect.new()
	fill.color = INK
	add_child(fill)
	fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas = Control.new()
	canvas.size = Vector2(1152, 720)
	add_child(canvas)
	art = Campus.new()
	art.reduced = options.get("reduced", false)
	art.elapsed = background_time
	canvas.add_child(art)
	var logo := Emblem.new()
	logo.position = Vector2(26, 28)
	logo.size = Vector2(420, 218)
	canvas.add_child(logo)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(48, 268)
	scroll.size = Vector2(395, 370)
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	canvas.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 7)
	scroll.add_child(column)
	first = _button("Continuar jogo" if has_progress else "Novo jogo", "play")
	column.add_child(first)
	column.add_child(_button("Cooperativo local", "coop"))
	column.add_child(_button("Álbum cultural", "album"))
	column.add_child(_button("Opções", "options"))
	column.add_child(_button("Sair", "quit"))
	if not notice.is_empty():
		var warning := Label.new()
		warning.text = notice
		warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warning.add_theme_font_override("font", Visual.Type.BODY)
		warning.add_theme_font_size_override("font_size", roundi(16 * float(options.get("scale", 1.0))))
		warning.add_theme_color_override("font_color", PAPER)
		warning.add_theme_color_override("font_outline_color", INK)
		warning.add_theme_constant_override("outline_size", 6)
		column.add_child(warning)
	if pending:
		column.add_child(_button("Tentar salvar", "save"))
	var footer_factor := minf(float(options.get("scale", 1.0)), 1.25)
	help_trigger = Visual.button("Como jogar", footer_factor, false, "help", Visual.GOLD)
	help_trigger.position = Vector2(48, 650)
	help_trigger.size = help_trigger.custom_minimum_size
	help_trigger.pressed.connect(_open_help)
	canvas.add_child(help_trigger)
	var tour_button := Visual.button("Retomar passeio", footer_factor, false, "pause", Visual.TEAL)
	tour_button.disabled = art.reduced
	tour_button.text = "Fundo estático" if art.reduced else "Pausar passeio"
	tour_button.position = Vector2(1120 - tour_button.custom_minimum_size.x, 650)
	tour_button.size = tour_button.custom_minimum_size
	tour_button.pressed.connect(func():
		art.set_motion_paused(not art.motion_paused)
		tour_button.pictogram = "play" if art.motion_paused else "pause"
		tour_button.text = "Retomar passeio" if art.motion_paused else "Pausar passeio")
	canvas.add_child(tour_button)
	controls.append(help_trigger)
	controls.append(tour_button)
	_build_help()
	get_viewport().size_changed.connect(_fit)
	_fit()
	first.grab_focus()
	if not options.get("reduced", false):
		column.modulate.a = 0.0
		create_tween().tween_property(column, "modulate:a", 1.0, 0.35)
		var breathing := logo.create_tween().set_loops()
		breathing.tween_property(logo, "position:y", 25.0, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		breathing.tween_property(logo, "position:y", 28.0, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _fit() -> void:
	if not is_inside_tree():
		return
	var available := get_viewport_rect().size
	size = available
	var factor := minf(available.x / Screen.SIZE.x, available.y / Screen.SIZE.y)
	canvas.scale = Vector2.ONE * factor
	var frame := Screen.design_area(available, factor)
	canvas.position = frame.position * -factor
	art.set_frame(frame)
	help.position = Vector2.ZERO
	help.size = Screen.SIZE
	help_shade.position = frame.position
	help_shade.size = frame.size

func _button(value: String, action: String) -> Button:
	var symbols := {"play":"play", "coop":"coop", "album":"book", "options":"options", "quit":"quit", "save":"save"}
	var trims := {"coop":Visual.TEAL, "album":Visual.GOLD, "options":Color("a6c2e0"), "quit":Color("e7a99d")}
	var factor: float = options.get("scale", 1.0)
	var button := Visual.button(value, factor, action == "play", symbols[action], trims.get(action, Visual.GOLD))
	button.paper = true
	button.display = true
	button.font_points = roundi(25 * factor)
	button.custom_minimum_size = Vector2(0, lerpf(58, 66, (factor - 1.0) / 0.5))
	controls.append(button)
	button.pressed.connect(func(): action_requested.emit(action))
	return button

func _open_help() -> void:
	for action in controls:
		action.focus_mode = Control.FOCUS_NONE
	help.show()
	help_accept.grab_focus()

func close_help() -> void:
	if not help.visible:
		return
	help.hide()
	for action in controls:
		action.focus_mode = Control.FOCUS_ALL
	help_trigger.grab_focus()

func _build_help() -> void:
	help = Control.new()
	help.mouse_filter = Control.MOUSE_FILTER_STOP
	help.hide()
	canvas.add_child(help)
	help_shade = ColorRect.new()
	help_shade.color = Color(0.025, 0.065, 0.102, 0.68)
	help.add_child(help_shade)
	var ticket := Ticket.new()
	help_card = ticket
	ticket.paper = false
	help.add_child(ticket)
	var body := VBoxContainer.new()
	body.custom_minimum_size.x = 570
	body.add_theme_constant_override("separation", 12)
	ticket.add_child(body)
	var factor: float = options.get("scale", 1.0)
	_help_line(body, "Seu primeiro dia no festival", 29, Visual.GOLD, factor)
	_help_line(body, "1. Pegue um componente por vez na bancada.", 17, Visual.PAPER, factor)
	_help_line(body, "2. Complete o kit na mesa. Toque para escolher e segure para retirar.", 17, Visual.PAPER, factor)
	_help_line(body, "3. Entregue o kit ao primeiro colega da fila.", 17, Visual.PAPER, factor)
	_help_line(body, "Esc ou Start abre a pausa e as receitas. O Modo Tranquilo funciona sem cronômetro.", 15, Visual.MUTED, factor)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	var demo := Visual.button("Sala de demonstração", factor, false, "help")
	demo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	demo.pressed.connect(func(): action_requested.emit("validation"))
	row.add_child(demo)
	help_accept = Visual.button("Entendi", factor, true, "check")
	help_accept.pressed.connect(close_help)
	row.add_child(help_accept)
	ticket.resized.connect(func(): ticket.position = (Screen.SIZE - ticket.size) * 0.5)
	ticket.size = Vector2(618, 300)
	ticket.position = (Screen.SIZE - ticket.size) * 0.5

func _help_line(row: VBoxContainer, value: String, points: int, color: Color, factor: float) -> void:
	var label := Visual.label(value, points, color, factor)
	label.custom_minimum_size.x = 570
	label.size.x = 570
	row.add_child(label)
