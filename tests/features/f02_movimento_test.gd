extends "res://tests/features/f01_test.gd"
## Reutiliza o condutor de teclado/A* de F01; testa kits nos quatro locais novos.
## P1 caminha durante todo o ciclo. Fixtures só posicionam P2 e o NPC antes do teste.
func run():
	game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await frames(2)
	game.store.path="user://f02_movement.cfg";game.store.backup="user://f02_movement.bak"
	game.store.options.bindings={};game.store.options.scale=1.0
	game.store.progress={"normal":{},"tranquilo":{}}
	for i in 3:game.store.progress.normal[str(i)]={"passed":true,"best":1200}
	for coop in [false,true]:
		root.get_node("SessaoJogador").cooperative=coop
		for phase in 4:
			game.start_phase(phase);await frames(2);game.begin_round()
			var state=game.round_state
			game.wind_due=10000;game.rival_due=10000
			for id in state.students.keys():state.remove_student(id)
			game._sync_students(0)
			var result:String="kit_medicina" if phase==0 else "kit_enade"
			var recipe:Dictionary=state.catalog.recipe_for(result)
			var id:int=state.spawn(1,recipe.profile,result)
			state.students[id].anxious=false;state.arrive(id)
			var actor=game._new_actor();actor.configure(id,recipe.profile,false);game.actors[id]=actor
			actor.position=game.queue_position(1,0);actor.destination=actor.position
			state.arrival_due=10000
			game.players[0].simulate_input=true
			if coop:game.players[1].position=Vector2(900,520)
			configure_player_nav()
			for ingredient in recipe.ingredients:
				var source:int=state.sources.find(ingredient)
				check(await move_to(game.source_position(source)-Vector2(0,52)),"caminha até material %d/%s/%s"%[phase,coop,ingredient])
				await tap()
				check(state.hands[0]==ingredient,"coleta da bancada %d/%s/%s"%[phase,coop,ingredient])
				check(await move_to(game.table_position(0)+Vector2(0,52)),"caminha até montagem %d/%s"%[phase,coop])
				await tap()
			check(state.tables[0].result==result,"kit direto completo %d/%s"%[phase,coop])
			key(true);await frames(30);key(false);await frames(1)
			check(state.hands[0]==result,"retira o kit %d/%s"%[phase,coop])
			check(await move_to(game.SPOTS[1]+Vector2(0,20)),"caminha para entrega %d/%s"%[phase,coop])
			await tap()
			check(state.served==1 and not state.students.has(id) and state.hands[0].is_empty(),"entrega dentro da paciência em Normal %d/%s"%[phase,coop])
			# Testa coleta do conteúdo atual após uma troca e mãos ocupadas.
			var previous:Array=state.sources.duplicate()
			state.swap_sources(0,1)
			check(await move_to(game.source_position(0)-Vector2(0,52)),"aproximação após troca %d/%s"%[phase,coop])
			await tap()
			check(state.hands[0]==previous[1],"coleta lê o material atual da bancada após troca %d/%s"%[phase,coop])
			await tap()
			check(state.hands[0]==previous[1],"mãos ocupadas preservam o material carregado %d/%s"%[phase,coop])
	var report={"checks":checks.size(),"failures":failures,"status":"passed" if failures.is_empty() else "failed","engine":Engine.get_version_info().string,"human_approval":"pending","note":"Normal, quatro mapas, individual/coop; NPC sem ansiedade, eventos/chegadas seguintes suspensos por fixture; sem teletransporte de P1 no ciclo"}
	FileAccess.open("res://tests/features/f02_movimento_revalidacao_janela.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	print(JSON.stringify(report));quit(0 if failures.is_empty() else 1)
