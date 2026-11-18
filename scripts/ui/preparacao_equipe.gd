extends VBoxContainer
signal changed
const Visual = preload("res://scripts/ui/festival_estilo.gd")
const Cast = preload("res://scripts/ui/elenco_previa.gd")
var factor := 1.0
var reduced := false
var selected := 0
var appearance: OptionButton
var cast: Control
var heading: Label
var names: Label
var summary: Label

func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 10)
	heading = Visual.label("Seu crachá", 25, Visual.INK, factor)
	add_child(heading)
	cast = Cast.new()
	cast.reduced = reduced
	add_child(cast)
	names = Visual.label("", 15, Visual.INK, factor)
	names.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(names)
	add_child(Visual.label("Quem será o jogador 1?", 14, Color("354e5c"), factor))
	appearance = OptionButton.new()
	appearance.add_item("Calouro · menino")
	appearance.add_item("Caloura · menina")
	appearance.select(selected)
	Visual.field(appearance, factor)
	appearance.item_selected.connect(func(_index: int): changed.emit())
	add_child(appearance)
	summary = Visual.label("", 15, Color("175257"), factor)
	add_child(summary)

func refresh(cooperative: bool, mode: String) -> void:
	heading.text = "Crachás da dupla" if cooperative else "Seu crachá"
	cast.update_team(appearance.selected, cooperative)
	var protagonists := ["Calouro", "Caloura"]
	names.text = "P1 · %s" % protagonists[appearance.selected]
	if cooperative:
		names.text += "     P2 · %s" % protagonists[1 - appearance.selected]
	summary.text = "%s  /  %s" % ["Tranquilo" if mode == "tranquilo" else "Normal", "Missão compartilhada" if cooperative else "Jornada individual"]
