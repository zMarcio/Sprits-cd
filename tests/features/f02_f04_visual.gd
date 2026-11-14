extends SceneTree
## Renders de fixtures; preserva as capturas históricas de F01.
const OUTPUT="res://docs/features/F02-F04/capturas/"
var game:Node2D
func _initialize():call_deferred("run")
func capture(name:String):
	game.board.queue_redraw();game.hud.queue_redraw()
	for visual in game.table_visuals+game.stock_visuals:visual.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUTPUT+name+".png")
func add_student(q:int,recipe:Dictionary):
	var state=game.round_state
	var id:int=state.spawn(q,recipe.profile,recipe.result)
	assert(id>0)
	state.students[id].anxious=recipe.profile=="padrao"
	state.arrive(id)
	var actor=game._new_actor();actor.configure(id,recipe.profile,state.students[id].anxious)
	actor.position=game.queue_position(q,state.queues[q].find(id));actor.destination=actor.position;game.actors[id]=actor
func run():
	game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await process_frame
	game.store.path="user://f02_visual.cfg";game.store.backup="user://f02_visual.bak"
	game.store.options.bindings={};game.store.options.scale=1.0
	for i in 3:game.store.progress.normal[str(i)]={"passed":true,"best":1200}
	root.get_node("SessaoJogador").cooperative=true
	for phase in 4:
		game.start_phase(phase);game.begin_round();game.set_physics_process(false)
		var state=game.round_state
		for id in state.students.keys():state.remove_student(id)
		game._sync_students(0)
		for actor in game.exiting:actor.hide()
		for q in 3:add_student(q,state.available_recipes[q%state.available_recipes.size()])
		state.students[state.queues[2][0]].patience=2
		state.tables[0].items=[state.available_recipes[0].ingredients[0]]
		state.hands[1]=state.available_recipes[0].ingredients[1]
		game.players[0].position=game.table_position(0)+Vector2(0,52)
		game.players[1].position=game.source_position(state.sources.size()-1)-Vector2(0,48)
		game.feedback_time=0;paused=true
		for scale in [1.0,1.5]:
			game.store.options.scale=scale
			await capture("mapa_%d_%d"%[phase+1,roundi(scale*100)])
		if phase==3:
			var remove:int=state.queues[2][0];state.remove_student(remove);game._sync_students(0)
			for actor in game.exiting:actor.hide()
			for recipe in state.available_recipes.slice(2,6):add_student(0,recipe)
			for scale in [1.0,1.25,1.5]:
				game.store.options.scale=scale
				await capture("fila_cinco_%d"%roundi(scale*100))
		paused=false
	game.store.options.scale=1.5;game.show_map();await process_frame
	await capture("selecao_escopos_150")
	game.sound._exit_tree();await create_timer(.3).timeout
	print("PASS F02–F04: quatro mapas/bancadas/fundos em 100 e 150; fila de cinco em 100/125/150; seleção em 150")
	quit()
