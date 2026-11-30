extends SceneTree
## F01: geometria + um ciclo real por modo de jogadores, sem teletransportar o jogador.
const Nav=preload("res://scripts/jogo/astar.gd")
var game:Node2D
var nav=Nav.new()
var checks:Array[String]=[]
var failures:Array[String]=[]
func _initialize():call_deferred("run")
func check(ok:bool,name:String):
	checks.append(name)
	if not ok:failures.append(name);print("FAIL ",name)
func frames(n:int):
	for i in n:await physics_frame
	await process_frame
func key(value:bool):
	var event:=InputEventKey.new();event.keycode=KEY_E;event.physical_keycode=KEY_E;event.pressed=value;Input.parse_input_event(event)
func tap():key(true);await frames(2);key(false);await frames(1)
func configure_player_nav():
	nav.cell_size=8
	nav.region=Rect2i(6,40,132,38) # Condutor de QA mais fino para passagens entre novos móveis.
	var rects:Array[Rect2]=game.player_solids()
	for i in rects.size():rects[i]=rects[i].grow(5) # Nav acrescenta 8, raio do jogador = 13.
	nav.configure(rects)
func move_to(goal:Vector2)->bool:
	var player=game.players[0]
	var route:Array=nav.path(player.position,goal)
	if route.is_empty():return false
	var ticks:=0
	while not route.is_empty() and ticks<900:
		var difference:Vector2=route[0]-player.position
		if difference.length()<4:route.pop_front();continue
		player.simulated_motion=difference.normalized()
		await frames(1);ticks+=1
	player.simulated_motion=Vector2.ZERO
	return player.position.distance_to(goal)<9
func run():
	game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await frames(2)
	game.store.path="user://f01_test.cfg";game.store.backup="user://f01_test.bak"
	game.store.progress={"normal":{},"tranquilo":{}}
	for i in 3:game.store.progress.normal[str(i)]={"passed":true,"best":1200}
	game.store.options.scale=1.0
	for coop in [false,true]:
		root.get_node("SessaoJogador").cooperative=coop
		for phase in 4:
			game.start_phase(phase);await frames(2);configure_player_nav()
			check(game.players.size()==(2 if coop else 1),"atores: fase %d coop %s"%[phase,coop])
			check(game.campus_camera.enabled and game.campus_camera.zoom==Vector2.ONE and game.campus_camera.get_screen_center_position().is_equal_approx(Vector2(576,360)),"câmera enquadra planta %d/%s"%[phase,coop])
			for player in game.players:check(player.topdown_view and player.sprite.visible and player.sprite.sprite_frames.resource_path.begins_with("res://personagens/"),"sprite original em %d/%s"%[phase,coop])
			var origin:Vector2=game.players[0].position
			for i in game.round_state.sources.size():check(not nav.path(origin,game.source_position(i)-Vector2(0,52)).is_empty(),"fonte alcançável %d/%s/%d"%[phase,coop,i])
			for i in game.round_state.tables.size():check(not nav.path(origin,game.table_position(i)+Vector2(0,52)).is_empty(),"mesa alcançável %d/%s/%d"%[phase,coop,i])
			for q in 3:
				check(not nav.path(origin,game.SPOTS[q]+Vector2(0,20)).is_empty(),"balcão alcançável %d/%s/%d"%[phase,coop,q])
				for spawn in game.SPAWNS:check(not game.navigation.path(spawn,game.queue_position(q,0)).is_empty(),"entrada NPC %d/%s/%d/%s"%[phase,coop,q,spawn])
				check(not game.navigation.path(game.queue_position(q,0),Vector2(-64,144)).is_empty(),"saída NPC %d/%s/%d"%[phase,coop,q])
				for slot in 5:
					var bubble:Rect2=game.board.bubble_rect(game.queue_position(q,slot))
					check(Rect2(0,80,1152,240).encloses(bubble),"balão enquadrado %d/%d"%[q,slot])
					for other in range(slot+1,5):check(not bubble.intersects(game.board.bubble_rect(game.queue_position(q,other))),"balões sem sobreposição %d/%d/%d"%[q,slot,other])
			for q in 3:
				for slot in 5:check(not game.navigation.path(game.Layout.ENTRANCE_CLEAR,game.queue_position(q,slot)).is_empty(),"portal alcança vaga %d/%d/%d/%s"%[q,slot,phase,coop])
			var solids:int=0
			for child in game.world.get_children():
				if child is StaticBody2D:solids+=1
			check(solids==game.player_solids().size(),"física usa toda planta %d/%s"%[phase,coop])
		# Fluxo real com inputs, movimento e colisões, em Biblioteca, sem relógio ativo.
		game.start_phase(0);await frames(2);game.begin_round();game.set_physics_process(true)
		game.round_state.arrival_due=10000;game.rival_due=10000;game.wind_due=10000
		game.players[0].simulate_input=true
		if coop:game.players[1].position=Vector2(920,520) # P2 estacionado; colisão verificada abaixo.
		var state=game.round_state
		for id in state.students.keys():state.remove_student(id)
		game._sync_students(0)
		var id:int=state.spawn(0,"medicina","kit_medicina")
		state.arrive(id)
		var actor=game._new_actor();actor.configure(id,"medicina",false);game.actors[id]=actor
		game._sync_students(0)
		game.actors[id].position=game.queue_position(0,0);game.actors[id].path.clear();game.actors[id].destination=game.actors[id].position
		state.arrival_due=10000
		configure_player_nav()
		for ingredient in ["livro_biologia","estetoscopio"]:
			check(await move_to(game.source_position(state.sources.find(ingredient))-Vector2(0,52)),"movimento real até "+ingredient+str(coop))
			await tap();game._flush_requests()
			check(state.hands[0]==ingredient,"coleta real "+ingredient+str(coop))
			check(await move_to(game.table_position(0)+Vector2(0,52)),"movimento real até mesa "+ingredient+str(coop))
			await tap();game._flush_requests()
		check(state.tables[0].result=="kit_medicina","autocraft preservado "+str(coop))
		key(true);await frames(30)
		game._flush_requests();key(false);await frames(1)
		check(state.hands[0]=="kit_medicina","retirada única por pressão longa "+str(coop))
		check(await move_to(game.SPOTS[0]+Vector2(0,20)),"caminhada real até entrega "+str(coop))
		await tap();game._flush_requests()
		check(state.served==1 and state.hands[0].is_empty(),"entrega FIFO real "+str(coop))
		# Movimento contra mesa deve parar no limite sólido, sem atravessar.
		await move_to(game.table_position(0)+Vector2(0,52))
		game.players[0].simulated_motion=Vector2.UP;await frames(60);game.players[0].simulated_motion=Vector2.ZERO
		check(game.players[0].position.y>=game.table_position(0).y+38,"mesa bloqueia jogador "+str(coop))
		if coop:
			game.players[0].position=Vector2(880,520);game.players[0].simulated_motion=Vector2.RIGHT
			await frames(40);game.players[0].simulated_motion=Vector2.ZERO
			check(game.players[0].position.distance_to(game.players[1].position)>=25 and game.players[0].position.x<game.players[1].position.x,"P1 e P2 bloqueiam um ao outro")
	# Todas as animações/variações antigas cabem entre o balão e o balcão.
	for folder in DirAccess.get_directories_at("res://personagens"):
		var path:="res://personagens/%s/animacoes.tres"%folder
		if not ResourceLoader.exists(path):continue
		var animations:SpriteFrames=load(path)
		for animation in animations.get_animation_names():
			for frame in animations.get_frame_count(animation):
				var texture:Texture2D=animations.get_frame_texture(animation,frame)
				var at:Vector2=game.queue_position(0,0)
				var bounds:=Rect2(at+(Vector2(0,-230)-texture.get_size()/2)*.12,texture.get_size()*.12)
				check(not bounds.intersects(game.board.bubble_rect(at)),"balão não cobre sprite original "+folder+animation+str(frame))
				check(bounds.size.x<game.Layout.QUEUE_STEP,"largura original cabe na fila "+folder+animation+str(frame))
	# A10/DEC-90: distribuição pela menor ocupação, com empate pelo RNG da rodada.
	for phase in 4:
		game.start_phase(phase);game.begin_round();game.set_physics_process(false)
		var dist_state=game.round_state
		for id in dist_state.students.keys():dist_state.remove_student(id)
		var cap:int=int(dist_state.phase.cap)
		for i in cap:
			dist_state.arrival_due=0;dist_state.spawn_blocked=false
			var picked:int=game._choose_queue()
			check(picked>=0 and dist_state.spawn(picked)>0,"chegada distribuída %d/%d"%[phase,i])
		var sizes:Array=dist_state.queues.map(func(queue):return queue.size())
		check(sizes.min()>=1 and sizes.max()-sizes.min()<=1,"três filas ocupadas e equilibradas %d %s"%[phase,sizes])
		check(not dist_state.can_spawn(),"teto global preservado %d"%phase)
	game.start_phase(3);game.begin_round();game.set_physics_process(false)
	var final_state=game.round_state
	for id in final_state.students.keys():final_state.remove_student(id)
	# AC-02: {2,0,1} escolhe a fila vazia.
	for q in [0,0,2]:final_state.spawn(q,"padrao","kit_enade")
	check(game._choose_queue()==1,"menor ocupação escolhe fila vazia")
	# AC-03: empate {1,1,1} repetível com a mesma seed e sem viés fixo.
	for id in final_state.students.keys():final_state.remove_student(id)
	for q in 3:final_state.spawn(q,"padrao","kit_enade")
	var seen:={}
	for seed in 30:
		final_state.rng.seed=seed;var first:int=game._choose_queue()
		final_state.rng.seed=seed;check(game._choose_queue()==first,"empate repetível seed %d"%seed)
		seen[first]=true
	check(seen.size()==3,"empate sorteia as três filas")
	# AC-04: fila cheia nunca é escolhida (sem teto global).
	for id in final_state.students.keys():final_state.remove_student(id)
	final_state.phase.cap=15
	for i in 5:check(final_state.spawn(0,"padrao","kit_enade")>0,"reserva fila 0 "+str(i))
	for seed in 20:
		final_state.rng.seed=seed;check(game._choose_queue() in [1,2],"fila cheia ignorada seed %d"%seed)
	for q in [1,1,1,1,1,2,2,2,2,2]:final_state.spawn(q,"padrao","kit_enade")
	check(game._choose_queue()==-1,"sem vaga suspende chegada")
	game.start_phase(3);game.begin_round();game.set_physics_process(false)
	var destination:=Vector2(game.source_position(0).x,648)
	check(not game.navigation.path(Vector2(-64,256),destination).is_empty(),"veterano chega ao lado externo das fontes")
	check(destination.y<674,"veterano permanece acima do rodapé")
	game.rival_target=0;game.rival_away=0
	for at in [Vector2(32,400),Vector2(400,648)]:
		game.rival.position=at
		game.players[0].position=Vector2(80,400) if at.x==32 else Vector2(400,594)
		var target:Dictionary=game._nearest_target(game.players[0])
		check(target.get("kind","")=="rival" and game.players[0].position.distance_to(target.position)<game.players[0].interaction_range,"alcance de interação pelo balcão externo "+str(at))
	game.store.options.bindings={"1:interagir":{"key":KEY_F,"location":KEY_LOCATION_UNSPECIFIED}}
	check(game.action_hint("interagir",0)=="F","rodapé respeita remapeamento de P1")
	var report={"checks":checks.size(),"failures":failures,"status":"passed" if failures.is_empty() else "failed","engine":Engine.get_version_info().string,"human_approval":"pending"}
	FileAccess.open("res://tests/features/f01_revalidacao_f06.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	print(JSON.stringify(report));quit(0 if failures.is_empty() else 1)
