extends SceneTree
const Controls=preload("res://scripts/jogador/controles.gd")
func _initialize():call_deferred("run")
func run():
	var game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await process_frame
	var session=root.get_node("SessaoJogador")
	session.cooperative=true;session.devices.assign([-1,0])
	game.store.options.bindings={"1:interagir":{"key":KEY_ENTER,"location":0}}
	assert(game._apply_bindings())
	var old=InputMap.action_get_events(Controls.action(1,"interagir"))[0].physical_keycode
	session.devices.assign([-1,-1])
	assert(not game._apply_bindings())
	assert(InputMap.action_get_events(Controls.action(1,"interagir"))[0].physical_keycode==old)
	game.start_phase(0);assert(game.round_state==null)
	game.store.options.bindings={"1:interagir":{"key":KEY_F,"location":0}}
	assert(game._apply_bindings())
	var event:=InputEventKey.new();event.physical_keycode=KEY_ENTER;event.pressed=true
	assert(not event.is_action_pressed(Controls.action(1,"interagir")))
	assert(event.is_action_pressed(Controls.action(2,"interagir")))
	assert(Controls.conflicts({},[-1,-1],true).is_empty())
	assert(Controls.conflicts({},[0,1],true).is_empty())
	assert(not Controls.conflicts({"1:interagir":{"key":KEY_Q}},[-1,0],true).is_empty())
	print("PASS A02: 9 assertions; conflicts rejected transactionally; valid mixed/keyboard/gamepad mappings preserved")
	quit()
