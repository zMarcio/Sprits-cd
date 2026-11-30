extends SceneTree
var game: Node2D
var failures: Array[String] = []
var checks: Array[String] = []
func _initialize() -> void:
	call_deferred("run_tests")
func check(value: bool, name: String) -> void:
	checks.append(name)
	if not value:failures.append(name)
	print(("PASS " if value else "FAIL ")+name)
func frames(count: int) -> void:
	for i in count:await physics_frame
	await process_frame
func run_tests() -> void:
	game=load("res://scenes/jogo/campanha.tscn").instantiate()
	root.add_child(game)
	await frames(2)
	game.store.path="user://scene_test.cfg";game.store.backup="user://scene_test.backup.cfg"
	game.store.progress={"normal":{},"tranquilo":{}}
	check(game.screen=="menu","UI: menu inicial abre")
	game.show_setup()
	check(game.menu_devices.size()==2,"UI: seleção permite dois dispositivos")
	root.get_node("SessaoJogador").cooperative=true
	game.start_phase(0)
	await frames(2)
	check(game.screen=="intro" and not game.round_state.active and game.players.size()==2,"CAM: introdução e dupla antes de iniciar")
	var initial: float=game.round_state.remaining
	await frames(20)
	check(game.round_state.remaining==initial,"CAM: introdução não consome tempo")
	game.round_state.rng.seed=57
	game.begin_round()
	var entering_actor: Node2D=game.actors.values()[0]
	check(entering_actor.entering and entering_actor.modulate.a==0.0,"NAV: aluno começa oculto no portal de entrada")
	await frames(200)
	check(not entering_actor.entering and entering_actor.modulate.a==1.0,"NAV: aluno aparece ao cruzar o portal")
	check(game.round_state.students.size()>0 and game.actors.size()==game.round_state.students.size(),"NAV: aluno spawna e ganha ator")
	var first: int=game.round_state.students.keys()[0]
	check(game.round_state.students[first].waiting,"NAV: aluno chega ao spot e inicia espera")
	var state=game.round_state
	var student: Dictionary=state.students[first]
	var recipe: Dictionary=state.catalog.recipe_for(student.kit)
	var player=game.players[0]
	player.position=game.source_position(0)-Vector2(0,65)
	check(game._nearest_target(player).get("kind", "")!="source","INV: item fora do alcance reduzido")
	player.position=game.source_position(0)-Vector2(0,55)
	check(game._nearest_target(player).get("kind", "")=="source","INV: item próximo permanece acessível")
	for ingredient in recipe.ingredients:
		var source: int=state.sources.find(ingredient)
		player.position=game.source_position(source)-Vector2(0,35)
		game._action_pressed(player,"interagir",Time.get_ticks_usec())
		game._flush_requests()
		check(state.hands[0]==ingredient,"E2E: fonte coleta "+ingredient)
		player.position=game.table_position(0)+Vector2(0,35)
		game._action_pressed(player,"interagir",Time.get_ticks_usec())
		game._flush_requests()
	check(state.tables[0].result==student.kit,"E2E: mesa produz kit pedido")
	game._action_pressed(player,"interagir",Time.get_ticks_usec())
	await frames(30)
	game._action_released(player,"interagir",Time.get_ticks_usec())
	check(state.hands[0]==student.kit and state.tables[0].result.is_empty(),"E2E: segurar interação retira kit único")
	player.position=game.SPOTS[student.queue]+Vector2(0,20)
	game._action_pressed(player,"interagir",Time.get_ticks_usec());game._flush_requests()
	check(state.served==1 and state.hands[0].is_empty() and not state.students.has(first),"E2E: kit entregue ao primeiro aluno")
	game._sync_students(0)
	check(not game.exiting.is_empty() and game.exiting[0].path[-1]==game.Layout.EXIT_OUTER,"NAV: aluno entregue caminha até a porta lateral")
	var departing_actor: Node2D=game.exiting[0]
	var animated_sideways := false
	var faded_at_exit := false
	for step in 200:
		var previous_x: float=departing_actor.position.x
		if departing_actor.advance(0.05):break
		if departing_actor.position.x > previous_x + 0.1 and departing_actor.sprite.animation == "walk_down":
			animated_sideways = true
		if departing_actor.modulate.a < 1.0:faded_at_exit = true
	check(animated_sideways and faded_at_exit and departing_actor.position.distance_to(game.Layout.EXIT_OUTER)<1,"NAV: saída anima e desaparece dentro da porta")
	initial=state.remaining
	var position: Vector2=player.position
	game.show_pause();await frames(30)
	check(state.remaining==initial and player.position==position,"UI: pausa integrada congela rodada")
	game._open_screen("options")
	game._back()
	check(game.screen=="pause" and paused,"UI: sair das opções não retoma partida")
	game.resume_round()
	game.wind_due=0.01
	await frames(3)
	check(game.wind_elapsed>=0 and player.external_velocity.length()>0,"EVT: vento soma empurrão ao jogador")
	var direction: Vector2=game.wind_direction
	game.wind_elapsed=2.99
	await frames(2)
	check(game.wind_direction!=direction,"EVT: vento muda de direção após três segundos")
	game.wind_elapsed=5.99
	await frames(2)
	check(game.wind_elapsed<0 and player.external_velocity==Vector2.ZERO,"EVT: vento encerra em seis segundos")
	game.rival_due=0
	await frames(2)
	check(game.rival_target>=0 and not game.rival.path.is_empty(),"EVT: rival usa rota externa aos pontos de coleta")
	var phase1_passed:=false
	for phase in 4:
		if phase>0:
			game.start_phase(phase)
			await frames(2)
			game.begin_round()
		state=game.round_state
		state.points=int(state.phase.goal)
		state.check_goal()
		state.remaining=.001
		await frames(3)
		check(game.screen=="result" and game.store.is_passed("normal",phase),"CAM: resultado salva pin da fase %d"%(phase+1))
	game.show_map()
	check(game.store.unlocked("normal").size()==4,"CAM: quatro fases liberadas por conclusões")
	game._open_screen("album")
	check(game.screen=="album","NAR: álbum abre com quatro pins")
	game._back()
	check(game.screen=="map","UI: pilha de telas retorna à origem")
	game.mode="tranquilo"
	game.start_phase(0);await frames(2);game.begin_round()
	state=game.round_state;state.points=int(state.phase.goal);state.check_goal()
	await frames(2)
	check(game.screen=="result" and game.store.is_passed("tranquilo",0),"CAM: meta encerra Tranquilo e salva separado")
	var report={"checks":checks.size(),"failures":failures,"status":"passed" if failures.is_empty() else "failed","engine":Engine.get_version_info().string,"human_approval":"pending"}
	var file:=FileAccess.open("res://tests/integracao/cena_resultado.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t"));file.close()
	print(JSON.stringify(report))
	quit(0 if failures.is_empty() else 1)
