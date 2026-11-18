extends Control
## Preparação visual desacoplada das regras de validação e persistência da campanha.
signal action_requested(action: String)
const Visual = preload("res://scripts/ui/festival_estilo.gd")
const Screen = preload("res://scripts/ui/tela_festival.gd")
const Campus = preload("res://scripts/ui/menu_campus.gd")
const Choices = preload("res://scripts/ui/preparacao_escolhas.gd")
const Ticket = preload("res://scripts/ui/festival_bilhete.gd")
const Team = preload("res://scripts/ui/preparacao_equipe.gd")
const LOGO = preload("res://assets/ui/menu/logo_pixel_v3.png")
var options: Dictionary = {}
var initial: Dictionary = {}
var background_time := 0.0
var canvas: Control
var background: Control
var shade: ColorRect
var choices: VBoxContainer
var team: VBoxContainer
var first: Button
var continue_button: Button
var factor := 1.0

func _ready() -> void:
	factor = float(options.get("scale", 1.0))
	var fallback := ColorRect.new()
	fallback.color = Visual.INK
	add_child(fallback)
	fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas = Control.new()
	canvas.size = Vector2(1152, 720)
	add_child(canvas)
	background = Campus.new()
	background.reduced = options.get("reduced", false)
	background.elapsed = background_time
	canvas.add_child(background)
	background.hero.hide()
	shade = ColorRect.new()
	shade.color = Color(0.025, 0.065, 0.11, 0.40)
	shade.size = Vector2(1152, 720)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(shade)
	_build_header()
	var left := _panel(Vector2(36, 150), Vector2(606, 476), false)
	choices = Choices.new()
	choices.factor = factor
	choices.initial = initial
	left.add_child(choices)
	var right := _panel(Vector2(660, 150), Vector2(456, 476), true)
	team = Team.new()
	team.factor = factor
	team.reduced = options.get("reduced", false)
	team.selected = initial.get("appearance", 0)
	right.add_child(team)
	choices.changed.connect(_refresh)
	team.changed.connect(_refresh)
	_build_footer()
	_refresh()
	get_viewport().size_changed.connect(_fit)
	_fit()
	first = choices.first
	first.grab_focus()
	if not options.get("reduced", false):
		shade.modulate.a = 0.0
		create_tween().tween_property(shade, "modulate:a", 1.0, 0.45)
		for column in [choices, team]:
			column.modulate.a = 0.0
			create_tween().tween_property(column, "modulate:a", 1.0, 0.35)

func _build_header() -> void:
	var logo := TextureRect.new()
	logo.texture = LOGO
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	logo.position = Vector2(36, 18)
	logo.size = Vector2(216, 112)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(logo)
	var step := Visual.label("FESTIVAL DA SAÚDE E CULTURA", 12, Visual.GOLD)
	step.position = Vector2(290, 28)
	step.size = Vector2(790, 20)
	canvas.add_child(step)
	var title := Visual.label("Inscrição para o festival", 34)
	title.position = Vector2(290, 50)
	title.size = Vector2(800, 48)
	canvas.add_child(title)
	var subtitle := Visual.label("Escolha como você vai ajudar no campus.", 16, Visual.PAPER)
	subtitle.position = Vector2(290, 101)
	subtitle.size = Vector2(640, 34)
	canvas.add_child(subtitle)
	var pause := Visual.button("Pausar fundo", 0.85, false, "pause")
	pause.position = Vector2(942, 93)
	pause.size = Vector2(174, 46)
	pause.disabled = options.get("reduced", false)
	pause.text = "Fundo estático" if pause.disabled else "Pausar fundo"
	pause.pressed.connect(func():
		background.set_motion_paused(not background.motion_paused)
		pause.pictogram = "play" if background.motion_paused else "pause"
		pause.text = "Retomar fundo" if background.motion_paused else "Pausar fundo")
	canvas.add_child(pause)

func _panel(at: Vector2, extent: Vector2, paper: bool) -> ScrollContainer:
	var panel := Ticket.new()
	panel.paper = paper
	panel.position = at
	panel.size = extent
	canvas.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	panel.add_child(scroll)
	return scroll

func _build_footer() -> void:
	var row := HBoxContainer.new()
	row.position = Vector2(36, 646)
	row.size = Vector2(1080, 54)
	row.add_theme_constant_override("separation", 12)
	canvas.add_child(row)
	var back := Visual.button("Voltar", minf(factor, 1.15), false, "back")
	back.custom_minimum_size.x = 142
	back.pressed.connect(func(): action_requested.emit("back"))
	row.add_child(back)
	var bindings := Visual.button("Teclas e opções", minf(factor, 1.15), false, "keyboard")
	bindings.custom_minimum_size.x = 270
	bindings.pressed.connect(func(): action_requested.emit("options"))
	row.add_child(bindings)
	var space := Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(space)
	continue_button = Visual.button("Abrir mapa do campus", minf(factor, 1.25), true, "map")
	continue_button.custom_minimum_size.x = 330
	continue_button.pressed.connect(func(): action_requested.emit("continue"))
	row.add_child(continue_button)

func _refresh() -> void:
	choices.set_notice("")
	team.refresh(choices.coop.button_pressed, "tranquilo" if choices.mode_picker.selected == 1 else "normal")

func selection_data() -> Dictionary:
	return {
		"mode": "tranquilo" if choices.mode_picker.selected == 1 else "normal",
		"coop": choices.coop.button_pressed,
		"appearance": team.appearance.selected,
		"devices": [choices.devices[0].get_selected_id() - 1, choices.devices[1].get_selected_id() - 1]
	}

func set_notice(value: String) -> void:
	choices.set_notice(value)

func has_open_popup() -> bool:
	if team.appearance.get_popup().visible:
		return true
	for device in choices.devices:
		if device.get_popup().visible:
			return true
	return false

func _fit() -> void:
	if not is_inside_tree():
		return
	var available := get_viewport_rect().size
	size = available
	var fit := minf(available.x / Screen.SIZE.x, available.y / Screen.SIZE.y)
	canvas.scale = Vector2.ONE * fit
	var frame := Screen.design_area(available, fit)
	canvas.position = frame.position * -fit
	background.set_frame(frame)
	shade.position = frame.position
	shade.size = frame.size
