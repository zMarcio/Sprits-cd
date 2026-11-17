extends SceneTree
## Fixture renderizada no Godot: janelas de cozinha no lugar das esteiras.
const OUTPUT="res://docs/features/F05-janela/capturas/"
var game:Node2D
func _initialize():call_deferred("run")
func capture(name:String):
	game.board.queue_redraw();game.hud.queue_redraw()
	for visual in game.table_visuals+game.stock_visuals+game.delivery_visuals:visual.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUTPUT+name+".png")
func student(q:int,recipe:Dictionary):
	var state=game.round_state
	var id:int=state.spawn(q,recipe.profile,recipe.result);assert(id>0)
	state.students[id].anxious=recipe.profile=="padrao";state.arrive(id)
	var actor=game._new_actor();actor.configure(id,recipe.profile,state.students[id].anxious)
	actor.position=game.queue_position(q,state.queues[q].find(id));actor.destination=actor.position;game.actors[id]=actor
func run():
	game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await process_frame
	game.store.path="user://janela_visual.cfg";game.store.backup="user://janela_visual.bak"
	game.store.options.bindings={};game.store.options.scale=1.0
	for i in 3:game.store.progress.normal[str(i)]={"passed":true,"best":1200}
	root.get_node("SessaoJogador").cooperative=true
	for phase in 4:
		game.start_phase(phase);game.begin_round();game.set_physics_process(false)
		var state=game.round_state
		for id in state.students.keys():state.remove_student(id)
		game._sync_students(0)
		for actor in game.exiting:actor.hide()
		for q in 3:student(q,state.available_recipes[q%state.available_recipes.size()])
		state.students[state.queues[2][0]].patience=2
		state.tables[0].items=[state.available_recipes[0].ingredients[0]]
		game.players[0].position=game.table_position(0)+Vector2(0,52)
		game.players[1].position=game.source_position(state.sources.size()-1)-Vector2(0,52)
		game.feedback_time=0;paused=true
		for scale in [1.0,1.25,1.5]:
			game.store.options.scale=scale
			await capture("mapa_%d_%d"%[phase+1,roundi(scale*100)])
		if phase==0:
			game.store.options.scale=1.0
			state.hands[0]=state.students[state.queues[0][0]].kit
			game.players[0].position=game.SPOTS[0]+Vector2(52,20)
			assert(state.deliver(0,0))
			game.delivery_visuals[0].advance(.16)
			await capture("kit_no_passa_pratos")
		if phase==3:
			state.remove_student(state.queues[2][0]);game._sync_students(0)
			for actor in game.exiting:actor.hide()
			for recipe in state.available_recipes.slice(2,6):student(0,recipe)
			game.store.options.scale=1.5
			await capture("fila_cinco_150")
		paused=false
	game.sound._exit_tree();await create_timer(.3).timeout
	print("PASS janelas: quatro mapas em 100/125/150, kit no peitoril e fila de cinco")
	quit()
