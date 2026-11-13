extends SceneTree
var game: Node2D
func _initialize() -> void:call_deferred("run_capture")
func capture(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tests/evidencias/"+name+".png")
func frames(count:int) -> void:
	for i in count:await physics_frame
	await process_frame
func run_capture() -> void:
	game=load("res://scenes/jogo/campanha.tscn").instantiate()
	root.add_child(game)
	await frames(2)
	game.store.path="user://visual_test.cfg";game.store.backup="user://visual_test.backup.cfg"
	game.store.progress={"normal":{},"tranquilo":{}}
	game.store.options.scale=1.0
	game.show_menu()
	await capture("integrado_menu")
	game.show_setup()
	await capture("integrado_selecao")
	game.show_map()
	await capture("integrado_mapa")
	root.get_node("SessaoJogador").cooperative=true
	game.start_phase(0)
	await capture("integrado_chanceler")
	game.begin_round()
	await frames(220)
	await capture("integrado_biblioteca")
	game.players[0].position=game.table_position(0)+Vector2(0,40)
	game.round_state.hands[0]="bolsa_reutilizavel";game.round_state.deposit(0,0)
	await capture("integrado_mesa")
	game.show_pause()
	game._open_screen("options")
	game.store.options.scale=1.5
	game.show_options()
	await capture("integrado_opcoes_150")
	game.store.options.scale=1.0
	for i in range(0,3):game.store.progress.normal[str(i)]={"passed":true,"best":1200}
	game.start_phase(1);game.begin_round();await frames(220)
	await capture("integrado_parque")
	game.start_phase(2)
	game.begin_round()
	# Cena de inspeção: todos os perfis para revisar pedidos e sinal de ansiedade.
	for id in game.round_state.students.keys():game.round_state.remove_student(id)
	game._sync_students(0)
	for data in [[0,"artes_design","kit_cordel"],[1,"padrao","kit_enade"],[2,"educacao_fisica","kit_energia"]]:
		var id:int=game.round_state.spawn(data[0],data[1],data[2])
		game.round_state.students[id].anxious=data[1]=="padrao"
		var actor=game._new_actor()
		actor.configure(id,data[1],data[1]=="padrao")
		actor.position=game.queue_position(data[0],0)
		game.actors[id]=actor
	game.wind_due=0
	await frames(90)
	await capture("integrado_cultural_vento")
	game.round_state.points=game.round_state.phase.goal;game.round_state.check_goal();game.round_state.finish()
	await frames(3)
	await capture("integrado_resultado")
	game._open_screen("album")
	await capture("integrado_album")
	game.start_phase(3);game.begin_round();await frames(90)
	await capture("integrado_festival")
	game.round_state.points=game.round_state.phase.goal;game.round_state.check_goal();game.round_state.finish()
	await frames(3)
	await capture("integrado_final")
	game.sound._exit_tree()
	await create_timer(0.2).timeout
	quit()
