extends Control
## Galeria de arte independente; não implementa as mecânicas do jogo.
var itens: Array = []
var grade: GridContainer
var resumo: Label
const CATEGORIAS := {"componentes": "Componentes", "kits": "Kits", "mobiliario": "Mesas e balcões", "interface": "Interface"}

func _ready() -> void:
	var conteudo = JSON.parse_string(FileAccess.get_file_as_string("res://assets/gameplay/manifest.json"))
	if conteudo is not Array:
		push_error("Manifesto de assets inválido.")
		return
	itens = conteudo
	var fundo := ColorRect.new()
	fundo.color = Color("0a1926")
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var margem := MarginContainer.new()
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "top", "right", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 24)
	add_child(margem)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 12)
	margem.add_child(coluna)
	var titulo := Label.new()
	titulo.text = "Caminhos da Unifor · Galeria de assets"
	titulo.add_theme_font_size_override("font_size", 28)
	coluna.add_child(titulo)
	var detalhe := Label.new()
	detalhe.text = "Arte separada para o protótipo. Kit ENADE aprovado e três estados da bancada. A galeria exibe arte, sem gameplay."
	detalhe.add_theme_font_size_override("font_size", 16)
	coluna.add_child(detalhe)
	var abas := HBoxContainer.new()
	abas.add_theme_constant_override("separation", 12)
	coluna.add_child(abas)
	for chave in CATEGORIAS:
		var botao := Button.new()
		botao.text = CATEGORIAS[chave]
		botao.custom_minimum_size = Vector2(170, 40)
		botao.pressed.connect(mostrar.bind(chave))
		abas.add_child(botao)
	resumo = Label.new()
	coluna.add_child(resumo)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(rolagem)
	grade = GridContainer.new()
	grade.columns = 6
	grade.add_theme_constant_override("h_separation", 12)
	grade.add_theme_constant_override("v_separation", 12)
	rolagem.add_child(grade)
	mostrar("componentes")

func mostrar(categoria: String) -> void:
	for filho in grade.get_children():
		grade.remove_child(filho)
		filho.queue_free()
	var quantidade := 0
	for item in itens:
		if item["categoria"] != categoria:
			continue
		var cartao := PanelContainer.new()
		cartao.custom_minimum_size = Vector2(166, 158)
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color("183046")
		estilo.set_corner_radius_all(10)
		estilo.content_margin_left = 8
		estilo.content_margin_right = 8
		estilo.content_margin_top = 8
		estilo.content_margin_bottom = 8
		cartao.add_theme_stylebox_override("panel", estilo)
		var coluna := VBoxContainer.new()
		cartao.add_child(coluna)
		var textura := TextureRect.new()
		textura.texture = load("res://assets/gameplay/" + item["arquivo"])
		textura.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		textura.custom_minimum_size = Vector2(144, 96)
		textura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		textura.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		coluna.add_child(textura)
		var nome := Label.new()
		nome.text = item["nome"]
		nome.custom_minimum_size.x = 144
		nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nome.add_theme_font_size_override("font_size", 14)
		coluna.add_child(nome)
		cartao.tooltip_text = item["arquivo"]
		grade.add_child(cartao)
		quantidade += 1
	resumo.text = "%s · %d arquivos" % [CATEGORIAS[categoria], quantidade]
