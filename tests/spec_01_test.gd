extends SceneTree
const Controls = preload("res://scripts/jogador/controles.gd")
const Router = preload("res://scripts/jogador/interacoes.gd")
var failures: Array[String] = []
var checks: Array[String] = []
var arena: Node2D

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	checks.append(message)
	if not ok:
		failures.append(message)
	print(("PASS " if ok else "FAIL ") + message)

func frames(count: int) -> void:
	for i in count:
		await physics_frame
	await process_frame

func begin() -> void:
	arena.pause_panel.get_child(0).get_child(1).pressed.emit()

func key(code: int, pressed: bool, echo: bool = false) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	event.echo = echo
	Input.parse_input_event(event)

func _run() -> void:
	arena = load("res://scenes/validacao/spec_01.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.mode_picker.select(1)
	arena.appearance_picker.select(1)
	arena._prepare_room()
	await frames(2)
	check(arena.players.size() == 2, "JOG-03: coop cria exatamente dois jogadores")
	check(arena.players[0].appearance == "menina" and arena.players[1].appearance == "menino", "JOG-08: aparências complementares")
	var p1 = arena.players[0]
	var p2 = arena.players[1]
	var before: Vector2 = p1.position
	Input.action_press(Controls.action(1, "direita"))
	await frames(12)
	check(p1.position == before and arena.elapsed == 0, "JOG-07: introdução bloqueia movimento e relógio")
	Input.action_release(Controls.action(1, "direita"))
	begin()
	p1.position = Vector2(160, 400)
	p2.position = Vector2(700, 500)
	before = p1.position
	var p2_before: Vector2 = p2.position
	Input.action_press(Controls.action(1, "direita"))
	await frames(30)
	Input.action_release(Controls.action(1, "direita"))
	var horizontal: float = p1.position.distance_to(before)
	check(horizontal > 50 and p2.position == p2_before, "JOG-03/04: entrada P1 não move P2")
	p1.position = before
	Input.action_press(Controls.action(1, "direita"))
	Input.action_press(Controls.action(1, "baixo"))
	await frames(30)
	Input.action_release(Controls.action(1, "direita"))
	Input.action_release(Controls.action(1, "baixo"))
	var diagonal: float = p1.position.distance_to(before)
	check(absf(diagonal - horizontal) < 4.0, "JOG-01: diagonal tem mesma velocidade (tolerância 4 px)")
	before = p1.position
	Input.action_press(Controls.action(2, "esquerda"))
	await frames(10)
	Input.action_release(Controls.action(2, "esquerda"))
	check(p1.position == before and p2.position.x < p2_before.x, "JOG-04: entrada P2 não move P1")
	p1.position = Vector2(70, 450)
	p1.external_velocity = Vector2(-300, 0)
	Input.action_press(Controls.action(1, "esquerda"))
	await frames(30)
	Input.action_release(Controls.action(1, "esquerda"))
	p1.external_velocity = Vector2.ZERO
	check(p1.position.x >= 60.0, "JOG-02: parede bloqueia movimento e contribuição externa")
	p1.position = Vector2(200, 500)
	p2.position = Vector2(260, 500)
	Input.action_press(Controls.action(1, "direita"))
	Input.action_press(Controls.action(2, "esquerda"))
	await frames(40)
	Input.action_release(Controls.action(1, "direita"))
	Input.action_release(Controls.action(2, "esquerda"))
	check(p1.position.x < p2.position.x and p1.position.distance_to(p2.position) >= 25.0, "JOG-02/07: jogadores não atravessam um ao outro")
	before = p1.position
	var old_time: float = arena.elapsed
	arena._toggle_pause()
	Input.action_press(Controls.action(1, "baixo"))
	await frames(20)
	check(p1.position == before and arena.elapsed == old_time, "JOG-07: pausa congela posição e relógio")
	Input.action_release(Controls.action(1, "baixo"))
	arena._toggle_pause()
	p1.position = Vector2(390, 475)
	p2.position = Vector2(450, 475)
	arena.target.available = true
	p1.held_item = ""
	p2.held_item = ""
	var count: int = arena.target.intent_count
	key(KEY_E, true)
	await frames(2)
	key(KEY_E, true, true)
	await frames(10)
	key(KEY_E, false)
	await frames(2)
	check(arena.target.intent_count == count + 1 and p1.held_item == "bloco_teste", "JOG-05: segurar/repetição de tecla não duplica intenção")
	check(p2.held_item.is_empty(), "JOG-04: E não interage em nome de P2")
	p1.held_item = ""
	arena.target.available = true
	var router = Router.new()
	router.submit(p1, arena.target, "interagir", 200)
	router.submit(p2, arena.target, "interagir", 100)
	router.flush()
	check(p2.held_item == "bloco_teste" and p1.held_item.is_empty(), "JOG-06: primeiro timestamp vence, mesmo P2 submetido depois")
	p2.held_item = ""
	arena.target.available = true
	p1.position = Vector2(100, 500)
	router.submit(p1, arena.target, "interagir", 100)
	router.submit(p2, arena.target, "interagir", 200)
	router.flush()
	check(p2.held_item == "bloco_teste", "JOG-06: intenção antiga fora do alcance não reserva item")
	p1.position = Vector2(390, 475)
	p2.held_item = ""
	arena.target.available = true
	router.submit(p2, arena.target, "interagir", 300)
	router.submit(p1, arena.target, "interagir", 300)
	router.flush()
	check(p2.held_item == "bloco_teste" and p1.held_item.is_empty(), "JOG-06: empate exato usa ordem dos eventos, sem preferência P1")
	var visual: String = p1.appearance
	arena._reload_room()
	await frames(2)
	check(arena.players[0].appearance == visual and arena.players[1].appearance != visual, "JOG-08: reabrir sala preserva seleção e dupla complementar")
	check(arena.dialog.text.contains("juntos"), "JOG-08: orientação reconhece dupla")
	arena._return_to_setup()
	arena.mode_picker.select(0)
	arena._prepare_room()
	await frames(2)
	check(arena.players.size() == 1, "JOG-03: individual cria exatamente um jogador")
	check(FileAccess.file_exists("user://spec01_aparencia.cfg"), "JOG-08: preferência visual gravada separada da campanha")
	Controls.configure(1, 3)
	Controls.configure(2, 5)
	var event := InputEventJoypadButton.new()
	event.device = 3
	event.button_index = JOY_BUTTON_A
	event.pressed = true
	check(event.is_action_pressed(Controls.action(1, "interagir")) and not event.is_action_pressed(Controls.action(2, "interagir")), "JOG-04: gamepad associado só aciona seu jogador")
	Controls.configure(1, -1)
	Controls.configure(2, -1)
	var modifier := InputEventKey.new()
	modifier.physical_keycode = KEY_SHIFT
	modifier.location = KEY_LOCATION_LEFT
	modifier.pressed = true
	check(not modifier.is_action_pressed(Controls.action(2, "descartar")), "JOG-04: Shift esquerdo não substitui Shift direito")
	modifier.location = KEY_LOCATION_RIGHT
	check(modifier.is_action_pressed(Controls.action(2, "descartar")), "JOG-04: Shift direito emite descarte P2")
	var result := {"engine": Engine.get_version_info().string, "checks": checks.size(), "failures": failures, "status": "passed" if failures.is_empty() else "failed", "physical_gamepads": "not tested", "human_approval": "pending"}
	var report := FileAccess.open("res://tests/spec_01_resultado.json", FileAccess.WRITE)
	report.store_string(JSON.stringify(result, "\t"))
	report.close()
	print(JSON.stringify(result))
	quit(0 if failures.is_empty() else 1)
