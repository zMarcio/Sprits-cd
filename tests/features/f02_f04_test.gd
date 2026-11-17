extends SceneTree
const Round=preload("res://scripts/jogo/rodada.gd")
const Catalog=preload("res://scripts/jogo/catalogo.gd")
var checks:=0
var failures:Array[String]=[]
var phases:Array
func _initialize():call_deferred("run")
func check(ok:bool,name:String):
	checks+=1
	if not ok:failures.append(name);print("FAIL ",name)
func state_for(data:Dictionary,seed_value:int=57):
	var state=Round.new();state.setup(data,false,true,seed_value);state.start();return state
func label_texts(node:Node)->Array[String]:
	var result:Array[String]=[]
	if node is Label or node is Button:result.append(node.text)
	for child in node.get_children():result.append_array(label_texts(child))
	return result
func run():
	phases=JSON.parse_string(FileAccess.get_file_as_string("res://data/fases.json"))
	var expected_profiles:Array=[["medicina","direito"],["educacao_fisica","padrao"],["artes_design","padrao"],["medicina","direito","padrao","educacao_fisica","artes_design"]]
	var expected_recipes:Array=[["medicina","direito"],["energia","antiestresse","enade"],["cordel","forro","enade"],["medicina","direito","energia","antiestresse","cordel","forro","enade"]]
	var expected_counts:=[4,7,7,15]
	for phase in 4:
		check(phases[phase].profiles==expected_profiles[phase],"perfis temáticos aprovados "+str(phase))
		check(phases[phase].recipes==expected_recipes[phase],"receitas temáticas aprovadas "+str(phase))
		var state=state_for(phases[phase])
		check(state.active and state.catalog.errors.is_empty(),"configuração válida "+str(phase))
		check(state.sources.size()==expected_counts[phase],"tipos de materiais exatos "+str(phase))
		var slots:Array=[]
		for group in state.source_groups:
			check(group.size()>0 and group.size()<=3,"máximo três componentes no tampo")
			for index in group:slots.append(index)
		var sorted:=slots.duplicate();sorted.sort()
		check(sorted==range(state.sources.size()),"cada componente ocupa um lugar, sem faltar/duplicar")
		for recipe in state.available_recipes:
			for item in recipe.ingredients:check(item in state.sources,"ingrediente disponível para "+recipe.id)
		for profile in Catalog.PROFILE_NAMES:
			if profile not in phases[phase].profiles:check(state.spawn(0,profile)==-1,"perfil proibido recusado "+profile)
		# Mesmo um kit existente no catálogo global não pode vazar de outro curso/mapa.
		for recipe in state.catalog.recipes:
			if recipe.id not in phases[phase].recipes:check(state.spawn(0,recipe.profile,recipe.result)==-1,"kit proibido recusado "+recipe.id)
		var before:Array=state.sources.duplicate();before.sort()
		state.swap_sources(0,state.sources.size()-1)
		var after:Array=state.sources.duplicate();after.sort()
		check(before==after,"troca só permuta componentes permitidos")
		for seed_value in range(8):
			state=state_for(phases[phase],seed_value)
			for sample in 32:
				var id:int=state.spawn(sample%3)
				check(id>0,"spawn habilitado")
				if id<0:continue
				var student:Dictionary=state.students[id]
				var recipe:Dictionary=state.catalog.recipe_for(student.kit)
				check(student.profile in phases[phase].profiles and recipe.id in phases[phase].recipes and recipe.profile==student.profile,"sorteio respeita mapa/perfil/receita")
				state.remove_student(id)
	# Perfil com duas receitas: habilitar só uma fecha todas as portas da outra.
	var restricted:Dictionary=phases[1].duplicate(true)
	restricted.profiles=["educacao_fisica"];restricted.recipes=["energia"]
	var state=state_for(restricted)
	check(state.sources==["maca","agua"],"Energia sem materiais de Antiestresse")
	check(state.spawn(0,"educacao_fisica","kit_antiestresse")==-1,"receita do perfil mas proibida no mapa é recusada")
	state.hands[0]="cha_camomila"
	check(not state.deposit(0,0) and state.hands[0]=="cha_camomila","montagem bloqueia componente de receita desabilitada")
	state.hands[0]="maca";check(state.deposit(0,0),"montagem habilitada recebe maçã")
	state.hands[0]="agua";check(state.deposit(0,0) and state.tables[0].result=="kit_energia","montagem habilitada gera Energia")
	for mutation in ["missing","empty","unknown","duplicate","profile_mismatch","profile_unknown","profile_without_recipe","profiles_empty","recipes_type"]:
		var bad:Dictionary=phases[0].duplicate(true)
		match mutation:
			"missing":bad.erase("recipes")
			"empty":bad.recipes=[]
			"unknown":bad.recipes=["inventada"]
			"duplicate":bad.recipes=["medicina","medicina","direito"]
			"profile_mismatch":bad.recipes.append("energia")
			"profile_unknown":bad.profiles.append("inventado")
			"profile_without_recipe":bad.recipes=["medicina"]
			"profiles_empty":bad.profiles=[]
			"recipes_type":bad.recipes="medicina"
		state=state_for(bad)
		check(not state.active and not state.catalog.errors.is_empty() and not state.can_spawn(),"dados inválidos impedem início: "+mutation)
	# UI e instâncias usam o mesmo escopo, inclusive após a troca de mapa.
	var game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await process_frame
	game.store.path="user://f04_test.cfg";game.store.backup="user://f04_test.bak"
	game.store.options.bindings={}
	for i in 3:game.store.progress.normal[str(i)]={"passed":true,"best":1200}
	for phase in [3,0,2,1]:
		game.start_phase(phase);await process_frame
		check(game.stock_visuals.size()==game.round_state.source_groups.size(),"móveis recriados na troca de mapa")
		check(game.round_state.sources.size()==expected_counts[phase] and game.actors.is_empty(),"troca sem NPCs/material do mapa anterior")
		game._open_screen("recipes");await process_frame
		var labels:Array=label_texts(game.menus)
		for recipe in game.round_state.catalog.recipes:check((recipe.name in labels)==(recipe.id in phases[phase].recipes),"receita da pausa corresponde ao escopo "+recipe.id)
	# A mesma restrição personalizada também vale na interface.
	game.phases[1]=restricted;game.start_phase(1);await process_frame
	game._open_screen("recipes")
	var labels:Array=label_texts(game.menus)
	check("Combo Energia" in labels and "Kit Antiestresse" not in labels,"pausa não revela receita desabilitada do mesmo perfil")
	var bad:Dictionary=phases[0].duplicate(true);bad.recipes=["inventada"]
	game.phases[0]=bad;game.start_phase(0);await process_frame
	check(game.screen=="configuration_error" and not game.round_state.active and game.players.is_empty(),"erro contextual aparece antes de criar jogadores/NPCs")
	check("Configuração inválida" in label_texts(game.menus),"UI mostra configuração inválida")
	var report={"checks":checks,"failures":failures,"status":"passed" if failures.is_empty() else "failed","engine":Engine.get_version_info().string,"human_approval":"pending"}
	FileAccess.open("res://tests/features/f02_f04_resultado.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	print(JSON.stringify(report));quit(0 if failures.is_empty() else 1)
