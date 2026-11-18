extends VBoxContainer
signal changed
const Visual = preload("res://scripts/ui/festival_estilo.gd")
var factor := 1.0
var initial: Dictionary = {}
var mode_picker: OptionButton
var coop: CheckButton
var devices: Array[OptionButton] = []
var mode_buttons: Array[Button] = []
var mode_detail: Label
var team_detail: Label
var notice: Label
var first: Button
var second_column: VBoxContainer

func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 10)
	add_child(Visual.label("RITMO DA JORNADA", 13, Visual.GOLD, factor))
	mode_picker = OptionButton.new()
	mode_picker.add_item("Normal")
	mode_picker.add_item("Tranquilo")
	mode_picker.select(1 if initial.get("mode", "normal") == "tranquilo" else 0)
	mode_picker.hide()
	add_child(mode_picker)
	var modes := HBoxContainer.new()
	modes.add_theme_constant_override("separation", 12)
	add_child(modes)
	for index in 2:
		var choice := Visual.button("Normal\nContra o relógio" if index == 0 else "Tranquilo\nSem cronômetro", factor, false, "clock" if index == 0 else "leaf")
		choice.custom_minimum_size.y = 72 * factor
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choice.toggle_mode = true
		choice.pressed.connect(_choose_mode.bind(index))
		modes.add_child(choice)
		mode_buttons.append(choice)
	mode_detail = Visual.label("", 15, Visual.MUTED, factor)
	add_child(mode_detail)
	coop = CheckButton.new()
	coop.text = "Cooperativo local"
	coop.button_pressed = initial.get("coop", false)
	Visual.field(coop, factor)
	coop.toggled.connect(func(_value: bool): _refresh())
	add_child(coop)
	team_detail = Visual.label("", 15, Visual.MUTED, factor)
	add_child(team_detail)
	add_child(Visual.label("CONTROLES DA EQUIPE", 13, Visual.GOLD, factor))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	for index in 2:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(column)
		column.add_child(Visual.label("P%d  ·  %s" % [index + 1, "Você" if index == 0 else "Sua dupla"], 15, Visual.PAPER, factor))
		var picker := OptionButton.new()
		picker.add_item("Teclado · WASD" if index == 0 else "Teclado · Setas", 0)
		for device in Input.get_connected_joypads():
			picker.add_item("Gamepad %d · %s" % [device + 1, Input.get_joy_name(device)], device + 1)
		var selected: int = initial.get("devices", [-1, -1])[index]
		picker.select(maxi(0, picker.get_item_index(selected + 1)))
		Visual.field(picker, factor)
		picker.item_selected.connect(func(_item: int): changed.emit())
		column.add_child(picker)
		devices.append(picker)
		if index == 1:
			second_column = column
	notice = Visual.label("", 15, Visual.GOLD, factor)
	notice.hide()
	add_child(notice)
	_refresh()
	first = mode_buttons[mode_picker.selected]

func _choose_mode(index: int) -> void:
	mode_picker.select(index)
	_refresh()

func _refresh() -> void:
	for index in mode_buttons.size():
		var selected := index == mode_picker.selected
		mode_buttons[index].set_pressed_no_signal(selected)
		mode_buttons[index].queue_redraw()
	mode_detail.text = "Atinja a meta antes do tempo acabar. Cada entrega conta." if mode_picker.selected == 0 else "Sem cronômetro e com paciência 50% mais lenta. Aproveite a jornada."
	team_detail.text = "Dois jogadores, um festival. Dividam as tarefas e compartilhem a meta." if coop.button_pressed else "Uma jornada individual. Ative a dupla para jogar com alguém neste computador."
	devices[1].disabled = not coop.button_pressed
	second_column.modulate.a = 1.0 if coop.button_pressed else 0.72
	changed.emit()

func set_notice(value: String) -> void:
	notice.text = value
	notice.visible = not value.is_empty()
	if notice.visible:
		var scroll := get_parent() as ScrollContainer
		if scroll != null:
			scroll.call_deferred("ensure_control_visible", notice)
