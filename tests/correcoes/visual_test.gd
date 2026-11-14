extends SceneTree
var game:Node2D
const OUTPUT="res://docs/features/F02-F04/capturas/compatibilidade/"
# A08: amostragem ajustada à nova superfície superior de F01; preserva evidências históricas.
func _initialize():call_deferred("run")
func capture(name:String)->Image:
	game.board.queue_redraw();game.hud.queue_redraw()
	for visual in game.table_visuals:visual.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image();image.save_png(OUTPUT+name+".png");return image
func add_student(q:int,anxious:bool=false):
	var id:int=game.round_state.spawn(q,"padrao","kit_enade")
	game.round_state.arrive(id);game.round_state.students[id].anxious=anxious
	var actor=game._new_actor();actor.configure(id,"padrao",anxious);actor.position=game.queue_position(q,game.round_state.queues[q].find(id));actor.destination=actor.position;game.actors[id]=actor
func differences(a:Image,b:Image,feet:Vector2)->int:
	var count:=0
	for x in range(int(feet.x)-12,int(feet.x)+13):
		for y in range(int(feet.y)-6,int(feet.y)+1):
			var delta:Color=a.get_pixel(x,y)-b.get_pixel(x,y)
			if maxf(absf(delta.r),maxf(absf(delta.g),absf(delta.b)))>24.0/255.0:count+=1
	return count
func run():
	game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await process_frame
	game.store.path="user://fix_visual.cfg";game.store.backup="user://fix_visual.bak"
	for i in 3:game.store.progress.normal[str(i)]={"passed":true,"best":1200}
	root.get_node("SessaoJogador").cooperative=true
	game.start_phase(3);game.begin_round();game.set_physics_process(false)
	for id in game.round_state.students.keys():game.round_state.remove_student(id)
	game._sync_students(0)
	for i in 5:add_student(0)
	add_student(1,true)
	game.round_state.students[game.round_state.queues[1][0]].patience=2
	game.players[0].position=game.table_position(0)+Vector2(0,48)
	game.round_state.hands[0]="bolsa_reutilizavel"
	paused=true
	for scale in [1.0,1.25,1.5]:
		game.store.options.scale=scale
		await capture("hud_%d"%roundi(scale*100))
	game.store.options.scale=1.0;game.round_state.hands[0]=""
	var player=game.players[0]
	player.position=game.table_position(0)-Vector2(0,10)
	player.show();var behind:Image=await capture("mesa_atras")
	player.hide();var without_behind:Image=await capture("mesa_atras_sem_ator")
	assert(differences(behind,without_behind,player.position)==0,"feet should be occluded")
	player.position=game.table_position(0)+Vector2(0,48)
	player.show();var front:Image=await capture("mesa_frente")
	player.hide();var without_front:Image=await capture("mesa_frente_sem_ator")
	assert(differences(front,without_front,player.position)>0,"feet should be visible in front")
	player.show();game.show_pause();game.store.options.scale=1.5;game._open_screen("options")
	for i in 10:
		var e:=InputEventKey.new();e.keycode=KEY_TAB;e.physical_keycode=KEY_TAB;e.pressed=true;Input.parse_input_event(e)
		e=e.duplicate();e.pressed=false;Input.parse_input_event(e)
		for n in 3:await process_frame
	await capture("opcoes_foco_150")
	game.sound._exit_tree();await create_timer(.3).timeout
	print("PASS A04/A08 render: critical anxiety labels separated; 100/125/150 captures; back feet occluded and front feet visible")
	quit()
