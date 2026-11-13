extends SceneTree
var game: Node2D
var checks: Array[String]=[]
var failures: Array[String]=[]
const Controls=preload("res://scripts/jogador/controles.gd")
func _initialize() -> void:call_deferred("run_tests")
func check(value:bool,text:String) -> void:
	checks.append(text)
	if not value:failures.append(text)
	print(("PASS " if value else "FAIL ")+text)
func key(code:int,pressed:bool) -> void:
	var event:=InputEventKey.new();event.physical_keycode=code;event.keycode=code;event.pressed=pressed
	Input.parse_input_event(event)
func run_tests() -> void:
	game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game)
	await process_frame
	game.store.path="user://options_test.cfg";game.store.backup="user://options_test.backup.cfg"
	game.store.options.bindings={}
	for player in [1,2]:Controls.configure(player)
	game._open_screen("options")
	game.capture_binding="1:interagir"
	key(KEY_Q,true);await process_frame;key(KEY_Q,false)
	check(game.capture_binding=="1:interagir" and game.binding_notice.text.contains("Conflito"),"UI: conflito de tecla é recusado")
	key(KEY_F,true);await process_frame;key(KEY_F,false)
	var remapped:=InputEventKey.new();remapped.physical_keycode=KEY_F
	check(game.capture_binding.is_empty() and InputMap.event_is_action(remapped,Controls.action(1,"interagir")),"UI: nova tecla é aplicada e salva")
	game.capture_binding="2:descartar"
	key(KEY_ESCAPE,true);await process_frame;key(KEY_ESCAPE,false)
	check(game.capture_binding.is_empty() and game.screen=="options","UI: Esc cancela captura sem sair das opções")
	game.store.options.scale=1.5;game.show_options();await process_frame
	check(game.menus.get_child(0).scale==Vector2(1.5,1.5),"UI: escala 150% aplicada ao painel")
	game._back()
	check(game.screen=="menu","UI: pilha retorna das opções ao menu")
	game.mode="normal";game.start_phase(0);await process_frame;game.begin_round()
	game.show_pause();var before:float=game.round_state.remaining
	game._open_screen("recipes");key(KEY_ESCAPE,true);await process_frame;key(KEY_ESCAPE,false)
	check(game.screen=="pause" and paused and game.round_state.remaining==before,"UI: Esc volta das receitas sem retomar gameplay")
	game.resume_round()
	game.round_state.remaining=100
	var held: Array=game.round_state.hands.duplicate()
	var table: Array=game.round_state.tables.duplicate(true)
	game._swap_components()
	check(game.round_state.hands==held and game.round_state.tables==table,"EVT: trocas não alteram mãos ou mesas")
	game._confirm_exit()
	check(game.screen=="confirm","CAM: sair exige confirmação")
	var report={"checks":checks.size(),"failures":failures,"status":"passed" if failures.is_empty() else "failed","engine":Engine.get_version_info().string}
	var file:=FileAccess.open("res://tests/integracao/opcoes_resultado.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t"));file.close()
	print(JSON.stringify(report));quit(0 if failures.is_empty() else 1)
