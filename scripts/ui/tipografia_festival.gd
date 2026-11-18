extends RefCounted
## A mesma família acompanha o jogo em qualquer computador.
const BODY = preload("res://assets/ui/fontes/Barlow-Regular.ttf")
const ACTION = preload("res://assets/ui/fontes/Barlow-SemiBold.ttf")
const DISPLAY = preload("res://assets/ui/fontes/BarlowCondensed-Bold.ttf")

static func theme() -> Theme:
	var result := Theme.new()
	result.default_font = BODY
	result.default_font_size = 18
	result.set_font("font", "Button", ACTION)
	result.set_font("font", "OptionButton", ACTION)
	result.set_font("title_font", "Window", DISPLAY)
	result.set_font_size("title_font_size", "Window", 23)
	return result
