extends SceneTree
## Integra entrega aceita/efeito, concorrência, pausa, redução de efeitos e foco real de coleta.
var game:Node2D
var checks:Array[String]=[]
var failures:Array[String]=[]
func _initialize():call_deferred("run")
func check(value:bool,name:String):
	checks.append(name)
	if not value:failures.append(name);print("FAIL ",name)
func frames(n:int):
	for i in n:await physics_frame
	await process_frame
func setup(phase:int=0):
	game.start_phase(phase);await frames(2);game.begin_round();game.set_physics_process(false)
	for id in game.round_state.students.keys():game.round_state.remove_student(id)
	game._sync_students(0)
	game.round_state.arrival_due=10000;game.wind_due=10000;game.rival_due=10000
func student(q:int,profile:String="medicina",kit:String="kit_medicina")->int:
	var id:int=game.round_state.spawn(q,profile,kit)
	game.round_state.arrive(id);return id
func request(player:int,q:int,time:int=10):
	game._enqueue(game.players[player],"interagir",{"kind":"delivery","index":q,"position":game.SPOTS[q]},time)
func run():
	game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await frames(2)
	game.store.path="user://f05_test.cfg";game.store.backup="user://f05_test.bak"
	game.store.options.bindings={};game.store.options.scale=1.0;game.store.options.reduced=false
	for i in 3:game.store.progress.normal[str(i)]={"passed":true,"best":1200}
	root.get_node("SessaoJogador").cooperative=true
	await setup()
	check(game.delivery_visuals.size()==3,"três janelas de entrega")
	for q in 3:check(not game.Layout.delivery_rect(q).intersects(game.board.order_rect(q)),"recibo não cobre a abertura da janela "+str(q))
	check(game.icon("res://assets/gameplay/entrega/passa_pratos_topdown.tres")!=null,"asset do passa-pratos superior importável")
	check(game.icon("res://assets/gameplay/mobiliario/topdown/bancada_base.tres")!=null,"asset de bancada top-down importável")
	var state=game.round_state
	var first:int=student(0);var second:int=student(0)
	for player in game.players:player.position=game.SPOTS[0]+Vector2(0,20)
	state.hands.assign(["kit_medicina","kit_medicina"])
	request(0,0);request(1,0);game._flush_requests()
	check(state.served==1 and state.hands[0].is_empty() and state.hands[1]=="kit_medicina","concorrência: só um atende o primeiro")
	check(game.delivery_visuals[0].effects.size()==1 and game.delivery_visuals[1].effects.is_empty(),"efeito nasce uma vez no módulo aceito")
	check(game.delivery_visuals[0].effects[0].kit=="kit_medicina" and not state.students.has(first),"efeito conserva ID do kit após remover NPC")
	check(game.delivery_visuals[0].display_state()=="ENTREGUE ✓","recusa concorrente não oculta confirmação da entrega aceita")
	var points:int=state.points
	game.delivery_visuals[0].advance(.2)
	check(game.delivery_visuals[0].effects.size()==1,"kit visível no peitoril durante confirmação")
	game.delivery_visuals[0].advance(.8)
	check(game.delivery_visuals[0].effects.is_empty() and state.points==points and state.served==1,"fim da animação não recompensa novamente")
	check(not state.students[second].ready_for_delivery,"efeito não libera sucessor antes da chegada")
	state.arrive(second);state.hands[0]="kit_direito"
	request(0,0);game._flush_requests()
	check(state.points==points-10 and state.hands[0]=="kit_direito" and game.delivery_visuals[0].effects.is_empty(),"kit errado mantém item e penalidade; sem despacho")
	check(game.delivery_visuals[0].display_state()=="RECUSADO !","tentativa recusada tem estado explícito")
	state.hands[0]="kit_medicina";state.students[second].patience=0
	request(0,0);game._flush_requests()
	check(state.served==1 and state.hands[0]=="kit_medicina" and game.delivery_visuals[0].effects.is_empty(),"prazo individual expirado não gera entrega")
	state.students[second].patience=20
	game.players[0].position=Vector2(900,500);request(0,0);game._flush_requests()
	check(state.served==1 and state.hands[0]=="kit_medicina","alcance impede despacho distante")
	game.players[0].position=game.SPOTS[0]+Vector2(0,20);state.hands[0]=""
	request(0,0);game._flush_requests()
	check(state.served==1 and game.feedback.contains("kit pronto"),"mãos vazias recebem orientação sem despacho")
	state.remove_student(second);state.hands[0]="kit_medicina"
	request(0,0);game._flush_requests()
	check(state.hands[0]=="kit_medicina" and game.feedback.contains("Aguarde um aluno"),"fila vazia preserva kit e orienta espera")
	await setup(3);state=game.round_state
	student(0,"padrao","kit_enade");student(1)
	state.hands.assign(["kit_enade","kit_medicina"])
	for i in 2:game.players[i].position=game.SPOTS[i]+Vector2(0,20);request(i,i)
	game._flush_requests()
	check(state.served==2 and game.delivery_visuals[0].effects.size()==1 and game.delivery_visuals[1].effects.size()==1,"dois pontos despacham simultaneamente")
	check(game.delivery_visuals[0].effects[0].kit=="kit_enade" and game.delivery_visuals[1].effects[0].kit=="kit_medicina","cada módulo guarda seu kit, sem cruzar filas")
	# Pausa real da cena e retomada: relógio visual e efeito seguem o mundo pausável.
	game.set_physics_process(true)
	game.show_pause()
	var kit_at:Vector2=game.delivery_visuals[0].kit_position()
	var elapsed:float=game.delivery_visuals[0].effects[0].elapsed
	await frames(8)
	check(game.delivery_visuals[0].kit_position()==kit_at and game.delivery_visuals[0].effects[0].elapsed==elapsed,"pausa congela a confirmação na janela")
	game.resume_round();await frames(4)
	check(game.delivery_visuals[0].effects[0].elapsed>elapsed and state.served==2,"retoma confirmação sem pontuar de novo")
	game.store.options.reduced=true
	kit_at=game.delivery_visuals[0].kit_position();await frames(6)
	check(game.delivery_visuals[0].kit_position()==kit_at,"janela mantém o kit parado no peitoril, também com efeitos reduzidos")
	game.store.options.reduced=false
	await setup(1)
	check(game.delivery_visuals.all(func(v):return v.effects.is_empty() and v.accepted_flash==0 and v.rejected_flash==0),"troca de fase limpa efeitos e confirmações")
	# Fecha a rodada antes de resolver inputs pendentes, preservando a precedência atual.
	state=game.round_state;student(0,"padrao","kit_enade")
	state.hands[0]="kit_enade";game.players[0].position=game.SPOTS[0]+Vector2(0,20)
	request(0,0);state.remaining=.001;game._physics_process(.01)
	check(state.served==0 and game.delivery_visuals[0].effects.is_empty(),"fechamento da rodada precede input e animação")
	await frames(2)
	# Geometria e foco: os lugares são os mesmos usados pela coleta real.
	for phase in 4:
		await setup(phase);state=game.round_state
		check(state.sources.size()==[4,7,7,15][phase],"escopo de materiais preservado "+str(phase))
		for group_index in state.source_groups.size():
			var top:Rect2=game.Layout.stock_top(group_index,state.source_groups.size())
			var slots:Array=state.source_groups[group_index]
			for source in slots:
				var position:Vector2=game.source_position(source)
				var icon:=Rect2(position-Vector2(16,16),Vector2(32,32))
				var rect:Rect2=game.Layout.source_slot_rect(source,state.source_groups)
				check(top.encloses(icon) and top.encloses(rect),"material/lugar dentro do tampo "+str(phase)+str(source))
				for other in slots:
					if source>=other:continue
					check(absf(position.x-game.source_position(other).x)>=36,"intervalo mínimo de quatro pixels entre ícones")
				game.players[0].position=position-Vector2(0,52)
				var target:Dictionary=game._nearest_target(game.players[0])
				check(target.get("kind","")=="source" and target.index==source,"alvo real corresponde ao lugar "+str(source))
				check(game.source_focuses().get(0,-1)==source,"foco identifica só o material escolhido")
		game.players[0].position=game.source_position(0)-Vector2(0,52)
		game.players[1].position=game.source_position(1)-Vector2(0,52)
		check(game.source_focuses().get(0,-1)==0 and game.source_focuses().get(1,-1)==1,"focos independentes no coop")
		check(game.board.source_context(0,0)[0].begins_with("Pegar:"),"mãos livres oferecem coleta")
		state.hands[0]=state.sources[0]
		check(game.board.source_context(0,0)[1].contains("Mãos ocupadas") and not game.board.source_context(0,0)[0].begins_with("Pegar:"),"mãos ocupadas não anunciam coleta disponível")
		state.hands[0]="";var previous:Array=state.sources.duplicate();state.swap_sources(0,1)
		check(game.board.source_context(0,0)[0].contains(state.catalog.name_of(previous[1])),"HUD usa conteúdo atual após troca")
		game._action_pressed(game.players[0],"interagir",20);game._flush_requests()
		check(state.hands[0]==previous[1],"coleta e foco usam o conteúdo atual")
	await setup(0);state=game.round_state
	state.source_groups=[[0],[1,2,3]] # Fixture da bancada de um lugar, sem alterar os tipos disponíveis.
	game.players[0].position=game.source_position(0)-Vector2(0,52)
	check(game.source_position(0)==game.Layout.stock_position(0,2),"bancada de um lugar centraliza seu componente")
	check(game.source_focuses().get(0,-1)==0,"foco funciona em bancada de um lugar")
	game._action_pressed(game.players[0],"interagir",30);game._flush_requests()
	check(state.hands[0]==state.sources[0],"coleta real funciona na bancada de um lugar")
	var report={"checks":checks.size(),"failures":failures,"status":"passed" if failures.is_empty() else "failed","engine":Engine.get_version_info().string,"human_approval":"pending"}
	FileAccess.open("res://tests/features/f05_topdown_resultado.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	print(JSON.stringify(report));quit(0 if failures.is_empty() else 1)
