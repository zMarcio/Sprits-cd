extends Node2D
const Visual = preload("res://scripts/ui/festival_estilo.gd")
var elenco: Array = []
var ator: CharacterBody2D
var indice: int = 0
var titulo: Label
var miniaturas: Array[AnimatedSprite2D] = []
var mostrar_costas: bool = false

func _ready() -> void:
	elenco = JSON.parse_string(FileAccess.get_file_as_string("res://personagens/elenco.json"))
	var cabecalho := Label.new()
	cabecalho.text = "CAMINHOS DA UNIFOR  /  ELENCO"
	cabecalho.add_theme_font_override("font", Visual.Type.DISPLAY)
	cabecalho.position = Vector2(28, 18)
	cabecalho.add_theme_font_size_override("font_size", 27)
	add_child(cabecalho)
	var ajuda := Label.new()
	ajuda.text = "Clique em um personagem. WASD / setas: mover  •  Tab: próximo  •  V: virar galeria"
	ajuda.add_theme_font_override("font", Visual.Type.BODY)
	ajuda.position = Vector2(28, 58)
	add_child(ajuda)
	for i in range(elenco.size()):
		var item: Dictionary = elenco[i]
		var pos := Vector2(28 + (i % 4) * 158, 110 + (i / 4) * 143)
		var botao := Button.new()
		Visual.native_action(botao)
		botao.focus_mode = Control.FOCUS_NONE
		botao.position = pos
		botao.size = Vector2(148, 133)
		botao.tooltip_text = item["nome"]
		botao.pressed.connect(selecionar.bind(i))
		add_child(botao)
		var preview := AnimatedSprite2D.new()
		preview.sprite_frames = load(item["frames"])
		preview.scale = Vector2.ONE * float(item["escala"])
		preview.position = pos + Vector2(74, 101)
		preview.offset.y = -float(item["altura_frame"]) / 2.0
		preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		preview.play("walk_down")
		add_child(preview)
		miniaturas.append(preview)
		var nome := Label.new()
		nome.text = item["nome"]
		nome.add_theme_font_override("font", Visual.Type.ACTION)
		nome.position = pos + Vector2(4, 107)
		nome.size.x = 140
		nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nome.add_theme_font_size_override("font_size", 12)
		add_child(nome)
	titulo = Label.new()
	titulo.add_theme_font_override("font", Visual.Type.DISPLAY)
	titulo.position = Vector2(702, 112)
	titulo.add_theme_font_size_override("font_size", 22)
	add_child(titulo)
	var dica := Label.new()
	dica.text = "ÁREA DE MOVIMENTO\n\nCima: costas\nBaixo: frente\nSoltar teclas: parado\n\nFrente/costas também são usadas\nao mover para os lados.\nNão há vistas laterais neste pacote."
	dica.add_theme_font_override("font", Visual.Type.BODY)
	dica.position = Vector2(702, 150)
	dica.add_theme_font_size_override("font_size", 16)
	add_child(dica)
	selecionar(0)
	queue_redraw()

func selecionar(novo_indice: int) -> void:
	indice = novo_indice
	if is_instance_valid(ator):
		remove_child(ator)
		ator.queue_free()
	var cena: PackedScene = load(elenco[indice]["cena"])
	ator = cena.instantiate()
	ator.position = Vector2(912, 502)
	add_child(ator)
	titulo.text = elenco[indice]["nome"]

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_TAB:
			selecionar((indice + 1) % elenco.size())
		elif event.keycode == KEY_V:
			mostrar_costas = not mostrar_costas
			for preview in miniaturas:
				preview.play("walk_up" if mostrar_costas else "walk_down")

func _process(_delta: float) -> void:
	if is_instance_valid(ator):
		ator.position.x = clampf(ator.position.x, 724.0, 1092.0)
		ator.position.y = clampf(ator.position.y, 402.0, 654.0)

func _draw() -> void:
	draw_style_box(_painel(), Rect2(688, 98, 436, 590))
	for y in range(384, 673, 32):
		for x in range(704, 1110, 32):
			draw_rect(Rect2(x, y, 31, 31), Color(0.12, 0.23, 0.26))

func _painel() -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.065, 0.13, 0.19)
	estilo.set_corner_radius_all(14)
	return estilo
