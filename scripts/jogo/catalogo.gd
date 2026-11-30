extends RefCounted
const PROFILE_NAMES := {"medicina":"Medicina","direito":"Direito","educacao_fisica":"Ed. Física","padrao":"ENADE","artes_design":"Artes/Design"}
var items: Dictionary = {}
var recipes: Array = []
var by_key: Dictionary = {}
var errors: Array[String] = []

func _init() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/catalogo.json"))
	items = data.items
	recipes = data.recipes
	validate()

static func key(ingredients: Array) -> String:
	var sorted := ingredients.duplicate()
	sorted.sort()
	return "|".join(sorted)

func validate() -> bool:
	errors.clear()
	by_key.clear()
	var ids: Array = []
	for recipe in recipes:
		if recipe.id in ids:
			errors.append("ID de receita duplicado: " + str(recipe.id))
		ids.append(recipe.id)
		if recipe.ingredients.is_empty() or not items.has(recipe.result) or items.get(recipe.result,{}).get("kind","") != "kit":
			errors.append("Receita inválida: " + str(recipe.id))
		for ingredient in recipe.ingredients:
			if not items.has(ingredient) or items[ingredient].kind != "component":
				errors.append("Componente inválido em " + str(recipe.id))
		var canonical := key(recipe.ingredients)
		if by_key.has(canonical):
			errors.append("Combinação duplicada: " + canonical)
		by_key[canonical] = recipe.result
	# Nenhuma receita completa pode impedir uma maior pelo autocraft imediato.
	for a in recipes:
		for b in recipes:
			if a.id != b.id and a.ingredients.size() < b.ingredients.size() and subset(a.ingredients, b.ingredients):
				errors.append("Autocraft ambíguo entre %s e %s" % [a.id, b.id])
	# Kahn só roda com IDs válidos; lista vazia indica ciclo no grafo componente -> kit.
	if errors.is_empty() and dependency_order().is_empty():
		errors.append("Ciclo nas dependências do catálogo")
	return errors.is_empty()

static func subset(part: Array, whole: Array) -> bool:
	var remaining := whole.duplicate()
	for item in part:
		var index := remaining.find(item)
		if index < 0:
			return false
		remaining.remove_at(index)
	return true

func candidates(content: Array, allowed: Array) -> Array:
	return recipes.filter(func(recipe): return recipe.profile in allowed and subset(content, recipe.ingredients))

func result(content: Array) -> String:
	return by_key.get(key(content), "")

func recipe_for(result_id: String) -> Dictionary:
	for recipe in recipes:
		if recipe.result == result_id:
			return recipe
	return {}

func name_of(id: String) -> String:
	return items.get(id, {}).get("name", id)

func components_for(profiles: Array) -> Array:
	var available: Array = []
	for recipe in recipes:
		if recipe.profile in profiles:
			for ingredient in recipe.ingredients:
				if ingredient not in available:
					available.append(ingredient)
	return available

func dependency_order() -> Array:
	# Kahn sobre as dependências reais componente -> resultado; não cria etapas.
	var degrees: Dictionary = {}
	var edges: Dictionary = {}
	for id in items:
		degrees[id] = 0
		edges[id] = []
	for recipe in recipes:
		for ingredient in recipe.ingredients:
			if recipe.result not in edges[ingredient]:
				edges[ingredient].append(recipe.result)
				degrees[recipe.result] += 1
	var queue: Array = []
	for id in degrees:
		if degrees[id] == 0:
			queue.append(id)
	var ordered: Array = []
	while not queue.is_empty():
		var id = queue.pop_front()
		ordered.append(id)
		for neighbor in edges[id]:
			degrees[neighbor] -= 1
			if degrees[neighbor] == 0:
				queue.append(neighbor)
	return ordered if ordered.size() == items.size() else []

func recipes_for_phase(phase: Dictionary) -> Array:
	# Perfis e receitas precisam ser declarados em cada mapa.
	var enabled: Array = phase.get("recipes",[])
	return recipes.filter(func(r):return r.profile in phase.get("profiles",[]) and r.id in enabled)

func validate_phase(phase: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	var context := "Fase %s: " % phase.get("name",phase.get("id","?"))
	var profiles = phase.get("profiles")
	if not profiles is Array or profiles.is_empty():
		issues.append(context+"lista de perfis vazia ou inválida.")
		return issues
	var known: Array = recipes.map(func(r):return r.profile)
	var seen: Array = []
	for profile in profiles:
		if profile not in known:issues.append(context+"perfil desconhecido: "+str(profile))
		if profile in seen:issues.append(context+"perfil duplicado: "+str(profile))
		seen.append(profile)
	var enabled = phase.get("recipes")
	if not enabled is Array or enabled.is_empty():
		issues.append(context+"lista de receitas vazia ou inválida.")
		return issues
	seen.clear()
	for id in enabled:
		if id in seen:issues.append(context+"receita duplicada: "+str(id))
		seen.append(id)
		var matches: Array = recipes.filter(func(r):return r.id==id)
		if matches.is_empty():issues.append(context+"receita desconhecida: "+str(id))
		elif matches[0].profile not in profiles:issues.append(context+"receita %s fora dos perfis habilitados."%id)
	for profile in profiles:
		if recipes.filter(func(r):return r.profile==profile and r.id in enabled).is_empty():issues.append(context+"perfil %s sem receita habilitada."%str(profile))
	return issues

func components_for_recipes(enabled: Array) -> Array:
	var available: Array = []
	for recipe in enabled:
		for ingredient in recipe.ingredients:
			if ingredient not in available:available.append(ingredient)
	return available

func source_groups(enabled: Array, components: Array) -> Array:
	# Componentes compartilhados não criam fontes duplicadas. Máximo três por móvel.
	var groups: Array = []
	var seen: Array = []
	for recipe in enabled:
		var group: Array = []
		for ingredient in recipe.ingredients:
			if ingredient in seen:continue
			seen.append(ingredient)
			group.append(components.find(ingredient))
			if group.size()==3:groups.append(group);group=[]
		if not group.is_empty():groups.append(group)
	# A bancada de três componentes ocupa o centro, reduzindo travessias no ENADE.
	if groups.size()>1:
		var largest:=0
		for i in groups.size():
			if groups[i].size()>groups[largest].size():largest=i
		if groups[largest].size()>2:
			var central:Array=groups.pop_at(largest)
			groups.insert(groups.size()/2,central)
	return groups
