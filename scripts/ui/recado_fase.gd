extends Control
## Recado breve antes da rodada, com guia opcional, vignette de foco e ações sempre visíveis.
signal start_requested
signal map_requested

const Visual = preload("res://scripts/ui/festival_estilo.gd")
const Attendance = preload("res://scripts/ui/atendimento_hud.gd")
const PORTRAIT = preload("res://personagens/03_chanceler/frente_parado.tres")
const CARD_WIDTH := 734.0
const CARD_MARGIN := 14
const MESSAGE_WIDTH := CARD_WIDTH - 2 * CARD_MARGIN - 104
const GUIDE_WIDTH := CARD_WIDTH - 2 * CARD_MARGIN - 24
const VIEW_SIZE := Vector2(1152, 720)

var phase: Dictionary
var controls: Array[String] = []
var scale_factor := 1.0
var hold_seconds := 0.4
var reduced := false
var tranquil := false
var card: PanelContainer
var guide: VBoxContainer
var guide_button: Button
var start_button: Button
var design: Control
var backdrop: ColorRect

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop = ColorRect.new()
	backdrop.color = Color(0.03, 0.08, 0.12, 0.36)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	design = Control.new()
	design.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(design)
	var palette := Attendance.palette(int(phase.id))
	card = PanelContainer.new()
	card.custom_minimum_size.x = CARD_WIDTH
	var card_style := Visual.box(Color("10283b"), palette[1], CARD_MARGIN)
	card_style.shadow_size = 10
	card_style.shadow_color = Color(0.01, 0.03, 0.06, 0.52)
	card.add_theme_stylebox_override("panel", card_style)
	design.add_child(card)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	card.add_child(body)
	_build_message(body, palette[1])
	_build_guide(body, palette[1])
	_build_actions(body)
	card.minimum_size_changed.connect(_measure_card)
	card.resized.connect(_position_card)
	get_viewport().size_changed.connect(_fit)
	_fit()
	start_button.grab_focus()
	if not reduced:
		card.modulate.a = 0.0
		create_tween().tween_property(card, "modulate:a", 1.0, 0.22)

func _build_message(body: VBoxContainer, accent: Color) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	body.add_child(row)
	var pass_photo := PanelContainer.new()
	pass_photo.custom_minimum_size = Vector2(88, 102)
	pass_photo.add_theme_stylebox_override("panel", Visual.box(Color("204459"), accent, 6))
	row.add_child(pass_photo)
	var portrait := TextureRect.new()
	portrait.texture = PORTRAIT
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pass_photo.add_child(portrait)
	var message := VBoxContainer.new()
	message.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	message.add_theme_constant_override("separation", 3)
	row.add_child(message)
	var envelope := HBoxContainer.new()
	envelope.add_theme_constant_override("separation", 8)
	message.add_child(envelope)
	_add_line(envelope, "RECADO DO CHANCELER", 11, Visual.GOLD, 240)
	var limit := "Sem cronômetro" if tranquil else "%d min" % int(float(phase.duration) / 60.0)
	var goal := _add_line(envelope, "%d pontos  ·  %s" % [phase.goal, limit], 12, accent, MESSAGE_WIDTH - 248)
	goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_add_line(message, phase.name, 22, Visual.PAPER, MESSAGE_WIDTH)
	_add_line(message, phase.tip, 16, Visual.PAPER, MESSAGE_WIDTH)

func _build_guide(body: VBoxContainer, accent: Color) -> void:
	var fold := PanelContainer.new()
	fold.add_theme_stylebox_override("panel", Visual.box(Color("18394d"), accent.darkened(0.45), 12))
	body.add_child(fold)
	guide = VBoxContainer.new()
	guide.add_theme_constant_override("separation", 5)
	fold.add_child(guide)
	_add_line(guide, "Pegue um material, monte o kit na mesa e entregue na janela.", 14, Visual.PAPER, GUIDE_WIDTH)
	var hold := ("%.1f" % hold_seconds).replace(".", ",")
	_add_line(guide, "Na mesa, toque para escolher. Segure por %s s para retirar." % hold, 13, Visual.MUTED, GUIDE_WIDTH)
	for entry in controls:
		_add_line(guide, entry, 12, accent, GUIDE_WIDTH)
	_add_line(guide, "Esc ou Start pausa a rodada e abre as receitas.", 12, Visual.MUTED, GUIDE_WIDTH)
	fold.hide()

func _add_line(parent: Control, value: String, font_size: int, color: Color, width: float) -> Label:
	var label := Visual.label(value, font_size, color, scale_factor)
	label.custom_minimum_size.x = width
	label.size.x = width
	parent.add_child(label)
	return label

func _build_actions(body: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	var back := Visual.button("Voltar ao mapa", scale_factor, false, "map")
	back.pressed.connect(map_requested.emit)
	row.add_child(back)
	guide_button = Visual.button("Fechar guia", scale_factor, false, "help")
	guide_button.text = "Como jogar"
	guide_button.pressed.connect(_toggle_guide)
	row.add_child(guide_button)
	start_button = Visual.button("Começar", scale_factor, true, "play")
	start_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_button.pressed.connect(start_requested.emit)
	row.add_child(start_button)
	for button in [back, guide_button, start_button]:
		button.custom_minimum_size.y = lerpf(44.0, 52.0, (scale_factor - 1.0) / 0.5)

func close_guide() -> bool:
	if not guide.get_parent().visible:
		return false
	_toggle_guide()
	guide_button.grab_focus()
	return true

func _toggle_guide() -> void:
	var fold := guide.get_parent() as Control
	fold.visible = not fold.visible
	guide_button.text = "Fechar guia" if fold.visible else "Como jogar"
	_measure_card()

func _measure_card() -> void:
	card.size = Vector2(CARD_WIDTH, card.get_combined_minimum_size().y)
	_position_card()

func _position_card() -> void:
	card.position = Vector2((VIEW_SIZE.x - CARD_WIDTH) * 0.5, VIEW_SIZE.y - card.size.y - 36.0)

func _fit() -> void:
	if not is_inside_tree():
		return
	size = get_viewport_rect().size
	if is_instance_valid(backdrop):
		backdrop.size = size
	var ratio := minf(size.x / VIEW_SIZE.x, size.y / VIEW_SIZE.y)
	design.scale = Vector2.ONE * ratio
	design.position = (size - VIEW_SIZE * ratio) * 0.5
	_position_card()
