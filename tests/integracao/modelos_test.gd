extends SceneTree
const Catalog = preload("res://scripts/jogo/catalogo.gd")
const Round = preload("res://scripts/jogo/rodada.gd")
const Heap = preload("res://scripts/jogo/min_heap.gd")
const Nav = preload("res://scripts/jogo/astar.gd")
const Save = preload("res://scripts/jogo/progresso.gd")
var checks: Array[String] = []
var failures: Array[String] = []
var phases: Array
func _initialize() -> void:
	call_deferred("run_tests")
func check(value: bool, name: String) -> void:
	checks.append(name)
	if not value:
		failures.append(name)
	print(("PASS " if value else "FAIL ") + name)
func make_round(index: int=0, quiet: bool=false):
	var state = Round.new()
	state.setup(phases[index],quiet,true,57)
	state.start()
	return state
func run_tests() -> void:
	phases = JSON.parse_string(FileAccess.get_file_as_string("res://data/fases.json"))
	var catalog = Catalog.new()
	check(catalog.errors.is_empty() and catalog.recipes.size()==7,"REC: catálogo válido com sete receitas")
	for recipe in catalog.recipes:
		var reversed: Array = recipe.ingredients.duplicate()
		reversed.reverse()
		check(catalog.result(recipe.ingredients)==recipe.result and catalog.result(reversed)==recipe.result,"REC: ordem independente " + recipe.id)
	check(catalog.candidates(["livro_biologia","caneta"],["medicina","direito"]).is_empty(),"REC: componente incompatível recusado")
	check(Catalog.key(["agua","agua"])!="agua" and not Catalog.subset(["agua","agua"],["agua","maca"]),"REC: chave e filtro preservam multiplicidade")
	check(catalog.dependency_order().size()==catalog.items.size(),"REC: Kahn valida dependências sem intermediários")
	var phase_data:Array=JSON.parse_string(FileAccess.get_file_as_string("res://data/fases.json"))
	var solo:Dictionary=Round.tuned(phase_data[3],false);var coop:Dictionary=Round.tuned(phase_data[3],true)
	check(int(solo.goal)==900 and int(solo.patience)==90 and int(coop.goal)==1200 and int(coop.patience)==60 and not solo.has("solo"),"CAM: ajuste solo das fases 3 e 4 só vale para um jogador (DEC-93)")
	check(int(Round.tuned(phase_data[0],false).goal)==int(phase_data[0].goal),"CAM: fases sem bloco solo não mudam")
	catalog.recipes.append({"id":"duplicada","ingredients":["estetoscopio","livro_biologia"],"result":"kit_direito","profile":"direito"})
	check(not catalog.validate(),"REC: catálogo ambíguo impedido antes da rodada")
	var state = make_round()
	state.collect(0,state.sources.find("livro_biologia"))
	check(not state.collect(0,state.sources.find("caneta")) and state.hands[0]=="livro_biologia","INV: um item, sem substituição")
	state.deposit(0,0)
	state.collect(0,state.sources.find("caneta"))
	check(not state.deposit(0,0) and state.hands[0]=="caneta" and state.tables[0].items==["livro_biologia"],"INV: depósito incompatível preserva mão e mesa")
	state.discard(0)
	state.collect(1,state.sources.find("estetoscopio"))
	state.deposit(1,0)
	check(state.tables[0].result=="kit_medicina" and state.tables[0].items.is_empty(),"INV: ambos contribuem e autocraft gera um kit")
	check(state.take(1,0,"kit_medicina") and not state.take(0,0,"kit_medicina"),"INV: retirada concorrente não duplica kit")
	check(not state.take(0,0,"livro_biologia") and state.hands[0].is_empty(),"INV: seleção obsoleta não retira outro item")
	var enade_state = make_round(1)
	for order in [["bolsa_reutilizavel","bloco_anotacoes","guia_preparacao_enade"],["guia_preparacao_enade","bolsa_reutilizavel","bloco_anotacoes"],["bloco_anotacoes","guia_preparacao_enade","bolsa_reutilizavel"]]:
		for item in order:
			enade_state.collect(0,enade_state.sources.find(item))
			enade_state.deposit(0,1)
		check(enade_state.tables[1].result=="kit_enade","REC: ENADE com três componentes " + str(order))
		enade_state.take(0,1,"kit_enade")
		enade_state.discard(0)
	var id: int = state.spawn(0,"medicina","kit_medicina")
	state.tick(2)
	check(state.students[id].patience==60,"ALU: caminhada não consome paciência")
	state.arrive(id)
	state.students[id].anxious=false
	state.tick(1)
	check(state.students[id].patience==59,"ALU: espera consome taxa normal")
	state.points=50
	state.combo=4
	state.hands[0]="kit_direito"
	check(not state.deliver(0,0) and state.points==40 and state.combo==0 and state.hands[0]=="kit_direito","INV: entrega errada −10/combo zero/kit preservado")
	state.hands[0]="kit_medicina"
	check(state.deliver(0,0) and state.served==1 and state.students.is_empty() and state.points==160,"CAM: entrega correta pontua e remove uma vez")
	var old_points: int=state.points
	check(not state.deliver(0,0) and state.points==old_points,"CAM: entrega repetida não duplica pontos")
	state=make_round()
	var head: int=state.spawn(0,"direito","kit_direito")
	var tail: int=state.spawn(0,"medicina","kit_medicina")
	state.arrive(head);state.arrive(tail)
	state.students[tail].patience=1
	state.refresh_urgency()
	state.hands[0]="kit_medicina"
	check(state.heap.peek()==tail and not state.deliver(0,0) and state.queues[0][0]==head,"ALU: urgência não reordena FIFO")
	state.students[head].patience=0.01
	state.students[tail].patience=20
	state.points=100;state.combo=3
	var old_time: float=state.remaining
	state.tick(0.02)
	check(state.lost==1 and state.points==80 and state.combo==0 and abs(state.remaining-(old_time-5.02))<0.001,"ALU: abandono aplica −20/−5/combo uma vez")
	check(state.students[tail].patience < 20,"ALU: avançar fila não reinicia paciência")
	state=make_round(3)
	for i in 5: state.spawn(0,"padrao","kit_enade")
	check(state.spawn(0,"padrao","kit_enade")==-1,"ALU: teto de cinco reservas por fila")
	check(state.spawn(1,"padrao","kit_enade")>0 and state.spawn(2,"padrao","kit_enade")==-1,"ALU: teto global de seis, sem multiplicar por fila")
	check(state.spawn(1,"direito","kit_enade")==-1,"ALU: perfil não pede kit fora do escopo")
	state=make_round(1,true)
	id=state.spawn(0,"padrao","kit_enade")
	state.students[id].anxious=true;state.arrive(id);state.tick(8)
	check(abs(state.students[id].patience-(float(state.phase.patience)-5))<0.001,"EVT: ansiedade tranquila consome 0,625×")
	state=make_round(1)
	id=state.spawn(0,"padrao","kit_enade")
	state.students[id].anxious=true;state.arrive(id);state.tick(8)
	check(state.students[id].patience==state.phase.patience-10,"EVT: ansiedade normal consome 1,25×")
	state=make_round(1)
	id=state.spawn(0,"padrao","kit_enade");state.arrive(id)
	state.students[id].patience=5
	check(state.refer(0) and state.referred==1 and state.lost==0 and state.points==25,"EVT: acolhimento crítico sem abandono")
	state=make_round()
	state.combo=99;id=state.spawn(0,"direito","kit_direito");state.arrive(id)
	state.students[id].patience=20;state.hands[0]="kit_direito";state.deliver(0,0)
	check(state.points==122,"CAM: bônus limitado a 15% e paciência proporcional")
	state=make_round()
	id=state.spawn(0,"medicina","kit_medicina");state.arrive(id)
	state.remaining=31
	state.tick(1)
	check(state.students[id].patience==29 and state.students[id].patience_limit==30,"ALU: paciência cai para 30 nos últimos 30 segundos")
	var late_id: int=state.spawn(1,"direito","kit_direito")
	check(state.students[late_id].patience==30 and state.students[late_id].patience_limit==30,"ALU: chegada tardia inicia com 30 segundos")
	state=make_round(0,true)
	id=state.spawn(0,"medicina","kit_medicina")
	check(state.students[id].patience==60,"ALU: modo tranquilo mantém 60 segundos")
	state.points=500;state.check_goal();state.points=400;state.remaining=.01;state.tick(.02)
	check(state.passed and not state.active,"CAM: aprovação memorizada até terminar pelo relógio")
	var frozen_points: int=state.points
	check(not state.collect(0,0) and state.points==frozen_points,"INV: estado encerrado rejeita ações tardias")
	state=make_round(0,true);state.points=500;state.check_goal()
	check(not state.active and state.passed,"CAM: tranquilo encerra por meta")
	var heap=Heap.new()
	heap.push(1,3);heap.push(2,1);heap.push(3,2)
	check(heap.pop()==2 and heap.pop()==3 and heap.pop()==1,"ALU: heap própria mantém ordem")
	var nav=Nav.new()
	nav.region=Rect2i(0,0,8,8);nav.blocked={Vector2i(2,2):true,Vector2i(2,3):true}
	var route: Array=nav.find_cells(Vector2i(0,0),Vector2i(7,7))
	var oracle:=AStarGrid2D.new()
	oracle.region=nav.region;oracle.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	oracle.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	oracle.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	oracle.update()
	for cell in nav.blocked: oracle.set_point_solid(cell)
	var oracle_path=oracle.get_id_path(Vector2i(0,0),Vector2i(7,7))
	var own_cost:=0.0;var expected_cost:=0.0
	for i in range(1,route.size()): own_cost+=Vector2(route[i]-route[i-1]).length()
	for i in range(1,oracle_path.size()): expected_cost+=Vector2(oracle_path[i]-oracle_path[i-1]).length()
	check(abs(own_cost-expected_cost)<.001 and not route.is_empty(),"NAV: A* próprio tem custo igual ao oráculo")
	var searches: int=nav.searches;nav.find_cells(Vector2i(0,0),Vector2i(7,7))
	check(nav.searches==searches and nav.cache_hits>0,"NAV: cache evita busca repetida")
	nav.cache.clear();nav.blocked={Vector2i(1,0):true,Vector2i(0,1):true}
	check(nav.find_cells(Vector2i(0,0),Vector2i(1,1)).is_empty(),"NAV: diagonal não corta cantos")
	var save=Save.new()
	save.path="user://integration_test.cfg";save.backup="user://integration_test.backup.cfg"
	for file in [save.path,save.backup]:
		if FileAccess.file_exists(file):DirAccess.remove_absolute(file)
	check(save.complete("normal",0,700,true)==OK,"SAVE: gravação automática válida")
	save.complete("normal",0,100,false)
	var reloaded=Save.new();reloaded.path=save.path;reloaded.backup=save.backup;reloaded.load_save()
	check(reloaded.is_passed("normal",0) and reloaded.progress.normal["0"].best==700,"SAVE: falha posterior não apaga pin ou recorde")
	check(1 in reloaded.unlocked("normal") and 1 not in reloaded.unlocked("tranquilo"),"CAM: BFS e modos separados")
	var corrupt:=FileAccess.open(save.path,FileAccess.WRITE);corrupt.store_string("INVALIDO");corrupt.close()
	reloaded=Save.new();reloaded.path=save.path;reloaded.backup=save.backup;reloaded.load_save()
	check(reloaded.is_passed("normal",0) and not reloaded.notice.is_empty(),"SAVE: corrupção recupera backup válido")
	var broken=Save.new();broken.path="user://pasta_inexistente/save.cfg";broken.backup="user://pasta_inexistente/save.bak"
	check(broken.complete("normal",0,500,true)!=OK and broken.pending and broken.is_passed("normal",0),"SAVE: falha de escrita mantém progresso em memória")
	var report={"checks":checks.size(),"failures":failures,"engine":Engine.get_version_info().string,"status":"passed" if failures.is_empty() else "failed","human_approval":"pending"}
	var file:=FileAccess.open("res://tests/integracao/modelos_resultado.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t"));file.close()
	print(JSON.stringify(report))
	quit(0 if failures.is_empty() else 1)
