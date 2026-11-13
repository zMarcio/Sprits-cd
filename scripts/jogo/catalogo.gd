extends RefCounted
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
