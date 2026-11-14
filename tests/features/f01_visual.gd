extends SceneTree
## Fixtures visuais; não representam partida vencida nem aceite humano.
var game:Node2D
const OUTPUT="res://docs/features/F02-F04/capturas/regressao-f01/"
func _initialize():call_deferred("run")
func capture(name:String):
	game.board.queue_redraw();game.hud.queue_redraw()
	for visual in game.table_visuals:visual.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image();img.save_png(OUTPUT+name+".png")
func add_student(q:int,profile:String,kit:String,anxiety:bool=false):
	var id:int=game.round_state.spawn(q,profile,kit)
	assert(id>0)
	game.round_state.arrive(id);game.round_state.students[id].anxious=anxiety
	var actor=game._new_actor();actor.configure(id,profile,anxiety)
	actor.position=game.queue_position(q,game.round_state.queues[q].find(id));actor.destination=actor.position;game.actors[id]=actor
func run():
	game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await process_frame
	game.store.path="user://f01_visual.cfg";game.store.backup="user://f01_visual.bak"
	for i in 3:game.store.progress.normal[str(i)]={"passed":true,"best":1200}
	root.get_node("SessaoJogador").cooperative=true
	for phase in 4:
		game.start_phase(phase);game.begin_round();game.set_physics_process(false)
		for id in game.round_state.students.keys():game.round_state.remove_student(id)
		game._sync_students(0)
		for q in 3:
			var recipe:Dictionary=game.round_state.available_recipes[q%game.round_state.available_recipes.size()]
			add_student(q,recipe.profile,recipe.result,recipe.profile=="padrao")
		game.round_state.students[game.round_state.queues[2][0]].patience=2
		game.round_state.tables[0].items=[game.round_state.available_recipes[0].ingredients[0]]
		game.round_state.hands[1]=game.round_state.available_recipes[0].ingredients[1]
		game.players[0].position=game.table_position(0)+Vector2(0,52)
		game.players[1].position=game.source_position(game.round_state.sources.size()-2)-Vector2(0,48)
		paused=true
		game.store.options.scale=1.0
		await capture("mapa_%d"%(phase+1))
		if phase==3:
			add_student(0,"direito","kit_direito")
			add_student(0,"padrao","kit_enade",true)
			add_student(0,"artes_design","kit_cordel")
			# cap global 6: cinco em uma fila e um na outra.
			var other:int=game.round_state.queues[2][0]
			game.round_state.remove_student(other);game._sync_students(0)
			for actor in game.exiting:actor.hide()
			add_student(0,"educacao_fisica","kit_energia")
			game.round_state.students[game.round_state.queues[1][0]].patience=2
			for scale in [1.0,1.25,1.5]:
				game.store.options.scale=scale
				await capture("fila_cinco_%d"%roundi(scale*100))
		paused=false
	game.sound._exit_tree()
	await create_timer(.3).timeout
	print("PASS F01: quatro mapas + fila de cinco/6 NPCs, 100/125/150 renderizados")
	quit()
