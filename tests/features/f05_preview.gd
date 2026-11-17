extends SceneTree
## Vídeo curto de fixture Godot: kits preparados para três entregas reais.
var game:Node2D
func _initialize():call_deferred("run")
func frames(n:int):
	for i in n:await physics_frame
	await process_frame
func run():
	game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await frames(2)
	game.store.path="user://f05_preview.cfg";game.store.backup="user://f05_preview.bak"
	game.store.options.bindings={};game.store.options.scale=1.0;game.store.options.reduced=false
	root.get_node("SessaoJogador").cooperative=true
	game.start_phase(0);await frames(2);game.begin_round()
	var state=game.round_state
	for id in state.students.keys():state.remove_student(id)
	game._sync_students(0)
	for actor in game.exiting:actor.hide()
	for q in 3:
		var recipe:Dictionary=state.available_recipes[q%2]
		var id:int=state.spawn(q,recipe.profile,recipe.result);state.arrive(id)
		var actor=game._new_actor();actor.configure(id,recipe.profile,false)
		actor.position=game.queue_position(q,0);actor.destination=actor.position;game.actors[id]=actor
	state.arrival_due=10000;game.wind_due=10000;game.rival_due=10000;game.feedback_time=0
	DirAccess.make_dir_recursive_absolute("/workspace/scratch/f05-preview-frames")
	for frame in 120:
		if frame in [5,45,85]:
			var q:int=int((frame-5)/40)
			var player:int=q%2
			state.hands[player]=state.students[state.queues[q][0]].kit
			game.players[player].position=game.SPOTS[q]+Vector2(52,20)
			game._action_pressed(game.players[player],"interagir",Time.get_ticks_usec());game._flush_requests()
		await frames(2);await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/workspace/scratch/f05-preview-frames/frame_%03d.png"%frame)
	assert(state.served==3,"preview deve executar três entregas válidas")
	game.sound._exit_tree();await create_timer(.3).timeout
	print("PASS F05: preview com três entregas válidas e animação real, 120 frames")
	quit()
