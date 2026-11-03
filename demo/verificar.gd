extends SceneTree
## Verifica recursos, reprodução real e controles sem abrir uma janela.
var falhas: int = 0

func _initialize() -> void:
	call_deferred("verificar")

func conferir(condicao: bool, mensagem: String) -> void:
	if not condicao:
		push_error(mensagem)
		falhas += 1

func tecla(codigo: Key, pressionada: bool) -> void:
	var evento := InputEventKey.new()
	evento.physical_keycode = codigo
	evento.pressed = pressionada
	var acao := "personagem_cima" if codigo == KEY_W else "personagem_baixo"
	conferir(InputMap.event_is_action(evento, acao), "Tecla não vinculada: " + acao)
	# Headless não dispõe de estado físico de teclado. Acione o mesmo InputMap.
	if pressionada:
		Input.action_press(acao)
	else:
		Input.action_release(acao)

func verificar() -> void:
	var elenco: Array = JSON.parse_string(FileAccess.get_file_as_string("res://personagens/elenco.json"))
	conferir(elenco.size() == 16, "O elenco precisa ter 16 personagens.")
	for item in elenco:
		var cena: PackedScene = load(item["cena"])
		conferir(cena != null, "Cena ausente: " + item["id"])
		if cena == null:
			continue
		var ator: CharacterBody2D = cena.instantiate()
		root.add_child(ator)
		ator.controlavel = false
		var sprite: AnimatedSprite2D = ator.get_node("AnimatedSprite2D")
		for nome in ["idle_down", "walk_down", "idle_up", "walk_up"]:
			conferir(sprite.sprite_frames.has_animation(nome), item["id"] + ": " + nome)
			var frames: int = sprite.sprite_frames.get_frame_count(nome)
			conferir(frames == (4 if nome.begins_with("walk") else 1), "Quantidade de frames: " + item["id"])
			for i in range(frames):
				var textura: Texture2D = sprite.sprite_frames.get_frame_texture(nome, i)
				conferir(textura != null and textura.get_width() > 0, "Textura inválida: " + item["id"])
				if textura is AtlasTexture:
					conferir(textura.atlas != null, "Atlas ausente: " + item["id"])
		sprite.play("walk_up")
		await create_timer(0.18).timeout
		conferir(sprite.frame != 0, "Animação não avançou: " + item["id"])
		ator.free()
	var galeria: Node2D = load("res://demo/galeria.tscn").instantiate()
	root.add_child(galeria)
	await process_frame
	for i in range(elenco.size()):
		galeria.selecionar(i)
		conferir(is_instance_valid(galeria.ator), "Seleção inválida.")
	# Aguarde saída das cenas antigas e estabilização da primeira física.
	await process_frame
	await physics_frame
	var jogador: CharacterBody2D = galeria.ator
	var inicio: Vector2 = jogador.position
	tecla(KEY_W, true)
	for _tick in range(8):
		await physics_frame
	conferir(jogador.position.y < inicio.y, "Tecla W não moveu o jogador.")
	conferir(jogador.get_node("AnimatedSprite2D").animation == "walk_up", "Subir não mostrou as costas.")
	tecla(KEY_W, false)
	for _tick in range(3):
		await physics_frame
	conferir(jogador.get_node("AnimatedSprite2D").animation == "idle_up", "Parar não preservou costas.")
	tecla(KEY_S, true)
	for _tick in range(5):
		await physics_frame
	conferir(jogador.get_node("AnimatedSprite2D").animation == "walk_down", "Descer não mostrou frente.")
	tecla(KEY_S, false)
	galeria.free()
	if falhas == 0:
		print("PASSOU: 16 cenas, 64 animações, reprodução, galeria, seleção e movimento frente/costas.")
	else:
		print("FALHOU: ", falhas, " verificações.")
	quit(0 if falhas == 0 else 1)
