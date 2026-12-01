extends RefCounted
signal event(kind: String, message: String)
signal delivery_accepted(queue: int, kit: String)
signal ended
const Catalog = preload("res://scripts/jogo/catalogo.gd")
const Heap = preload("res://scripts/jogo/min_heap.gd")
var catalog = Catalog.new()
var phase: Dictionary
var tranquil := false
var active := false
var points := 0
var combo := 0
var max_combo := 0
var passed := false
var remaining := 0.0
var elapsed := 0.0
var served := 0
var lost := 0
var referred := 0
var hands: Array[String] = ["", ""]
var tables: Array[Dictionary] = []
var queues: Array = [[], [], []]
var students: Dictionary = {}
var next_id := 1
var rng := RandomNumberGenerator.new()
var arrival_due := 0.0
var spawn_blocked := false
var heap = Heap.new()
var heap_due := 0.0
var sources: Array = []
var available_recipes: Array = []
var source_groups: Array = []
# Parametrização provisória do acolhimento, aberta à avaliação do usuário.
var health_enabled := true
var critical_fraction := 0.2
var referral_points := 25
const LATE_ROUND_SECONDS := 30.0

## DEC-93: o bloco "solo" de data/fases.json substitui valores quando há um só jogador.
static func tuned(data: Dictionary, cooperative: bool) -> Dictionary:
	var result := data.duplicate(true)
	if not cooperative and data.has("solo"):
		result.merge(data.solo, true)
	result.erase("solo")
	return result

func setup(data: Dictionary, quiet: bool, cooperative: bool, random_seed: int = -1) -> void:
	var tuning = JSON.parse_string(FileAccess.get_file_as_string("res://data/ajustes.json"))
	health_enabled = tuning.health_enabled
	critical_fraction = tuning.health_critical_fraction
	referral_points = tuning.health_points
	phase = tuned(data, cooperative)
	tranquil = quiet
	remaining = phase.duration
	if random_seed < 0:
		rng.randomize()
	else:
		rng.seed = random_seed
	for i in (2 if cooperative else 1):
		tables.append({"items": [], "result":"", "version":0})
	catalog.errors.append_array(catalog.validate_phase(phase))
	if not catalog.errors.is_empty():return
	available_recipes = catalog.recipes_for_phase(phase)
	sources = catalog.components_for_recipes(available_recipes)
	source_groups = catalog.source_groups(available_recipes,sources)

func start() -> void:
	active = catalog.errors.is_empty()

func rate(student: Dictionary) -> float:
	return (0.5 if tranquil else 1.0) * (1.25 if student.anxious else 1.0)

func tick(delta: float) -> void:
	if not active:
		return
	elapsed += delta
	if not tranquil:
		remaining = maxf(0, remaining - delta)
		if remaining <= LATE_ROUND_SECONDS:
			for student in students.values():
				student.patience = minf(student.patience, LATE_ROUND_SECONDS)
				student.patience_limit = minf(float(student.get("patience_limit", phase.patience)), LATE_ROUND_SECONDS)
		if remaining <= 0:
			finish()
			return
	var expired: Array[int] = []
	for id in students:
		var student: Dictionary = students[id]
		if student.waiting:
			student.patience = maxf(0, student.patience - delta * rate(student))
			if student.patience <= 0:
				expired.append(id)
	for id in expired:
		if not active:
			break
		remove_student(id)
		lost += 1
		points = maxi(0, points - 20)
		combo = 0
		if not tranquil:
			remaining = maxf(0, remaining - 5)
		event.emit("abandon", "Aluno saiu: −20 pontos, combo zerado%s." % ("" if tranquil else ", −5 segundos"))
		if not tranquil and remaining <= 0:
			finish()
	if not active:
		return
	if students.size() >= int(phase.cap) or queues.all(func(queue): return queue.size() >= 5):
		spawn_blocked = true
	elif spawn_blocked:
		arrival_due = rng.randf_range(phase.arrival[0], phase.arrival[1])
		spawn_blocked = false
	else:
		arrival_due = maxf(0, arrival_due - delta)
	heap_due -= delta
	if heap_due <= 0:
		refresh_urgency()
		heap_due = 0.5

func refresh_urgency() -> void:
	heap.clear()
	for id in students:
		var student: Dictionary = students[id]
		if student.waiting:
			heap.push(id, student.patience / rate(student))

func can_spawn() -> bool:
	return active and not spawn_blocked and arrival_due <= 0 and students.size() < int(phase.cap)

func spawn(queue: int, profile: String = "", kit: String = "") -> int:
	if not active or queue < 0 or queue > 2 or queues[queue].size() >= 5 or students.size() >= int(phase.cap):
		return -1
	if profile.is_empty():
		profile = phase.profiles[rng.randi_range(0, phase.profiles.size() - 1)]
	if profile not in phase.profiles:
		return -1
	var allowed: Array = available_recipes.filter(func(recipe): return recipe.profile == profile)
	if allowed.is_empty():return -1
	if kit.is_empty():
		kit = allowed[rng.randi_range(0, allowed.size() - 1)].result
	if allowed.filter(func(recipe): return recipe.result == kit).is_empty():
		return -1
	var id := next_id
	next_id += 1
	var patience_limit: float = LATE_ROUND_SECONDS if not tranquil and remaining <= LATE_ROUND_SECONDS else float(phase.patience)
	students[id] = {"id":id, "profile":profile, "kit":kit, "queue":queue, "waiting":false, "ready_for_delivery":false, "patience":patience_limit, "patience_limit":patience_limit, "anxious":profile == "padrao" and rng.randf() < float(phase.anxiety)}
	queues[queue].append(id)
	arrival_due = rng.randf_range(phase.arrival[0], phase.arrival[1])
	return id

func arrive(id: int) -> void:
	if active and students.has(id):
		students[id].waiting = true
		students[id].ready_for_delivery = queues[students[id].queue][0] == id

func remove_student(id: int) -> void:
	if not students.has(id):
		return
	var queue: Array = queues[students[id].queue]
	var was_head: bool = queue[0] == id
	queue.erase(id)
	if was_head and not queue.is_empty():
		students[queue[0]].ready_for_delivery = false
	students.erase(id)
	refresh_urgency()

func collect(player: int, source: int) -> bool:
	if not active or player < 0 or player >= hands.size() or source < 0 or source >= sources.size():
		return false
	if not hands[player].is_empty():
		event.emit("error", "Libere as mãos antes de pegar outro item.")
		return false
	hands[player] = sources[source]
	event.emit("collect", catalog.name_of(hands[player]))
	return true

func deposit(player: int, table: int) -> bool:
	if not active or table < 0 or table >= tables.size() or hands[player].is_empty():
		return false
	var station: Dictionary = tables[table]
	if not station.result.is_empty() or catalog.items[hands[player]].kind != "component":
		event.emit("error", "Mesa ocupada ou item não é componente.")
		return false
	var proposed: Array = station.items.duplicate()
	proposed.append(hands[player])
	if candidates(proposed).is_empty():
		event.emit("error", "Esse componente não combina. Continua nas suas mãos.")
		return false
	station.items = proposed
	hands[player] = ""
	station.version += 1
	var result: String = catalog.result(proposed)
	if not result.is_empty():
		station.result = result
		station.items = []
		event.emit("craft", "%s pronto! Segure interação para recolher." % catalog.name_of(result))
	else:
		event.emit("deposit", "Componente na mesa. Busque o próximo.")
	return true

func table_items(table: int) -> Array:
	if table < 0 or table >= tables.size():
		return []
	return [tables[table].result] if not tables[table].result.is_empty() else tables[table].items.duplicate()

func take(player: int, table: int, expected: String) -> bool:
	if not active or not hands[player].is_empty() or expected.is_empty() or table < 0 or table >= tables.size():
		return false
	var station: Dictionary = tables[table]
	if station.result == expected:
		station.result = ""
	elif expected in station.items:
		station.items.erase(expected)
	else:
		event.emit("error", "O item selecionado não está mais na mesa.")
		return false
	hands[player] = expected
	station.version += 1
	event.emit("take", "Retirado: " + catalog.name_of(expected))
	return true

func deliver(player: int, queue: int) -> bool:
	if not active or queue < 0 or queue > 2 or queues[queue].is_empty() or hands[player].is_empty():
		return false
	var student: Dictionary = students[queues[queue][0]]
	if not student.waiting or not student.get("ready_for_delivery",false) or student.patience <= 0:
		event.emit("error", "Aguarde o primeiro aluno chegar ao atendimento.")
		return false
	if hands[player] != student.kit:
		points = maxi(0, points - 10)
		combo = 0
		event.emit("error", "Pedido diferente: −10 pontos, combo zerado. Kit preservado.")
		return false
	var earned := roundi(100 * (1 + mini(combo, 15) * 0.01) + 20 * clampf(student.patience / float(student.get("patience_limit", phase.patience)), 0, 1))
	hands[player] = ""
	remove_student(student.id)
	points += earned
	combo += 1
	max_combo = maxi(max_combo, combo)
	served += 1
	event.emit("correct", "+%d pontos! Colega atendido." % earned)
	delivery_accepted.emit(queue,student.kit)
	check_goal()
	return true

func refer(queue: int) -> bool:
	if not active or not health_enabled or int(phase.id) < 1 or queues[queue].is_empty():
		return false
	var student: Dictionary = students[queues[queue][0]]
	if not student.waiting or not student.get("ready_for_delivery",false) or student.patience <= 0 or student.patience / float(student.get("patience_limit", phase.patience)) > critical_fraction:
		event.emit("error", "Encaminhamento disponível apenas no primeiro aluno em estado crítico.")
		return false
	remove_student(student.id)
	referred += 1
	points += referral_points
	event.emit("health", "Colega acolhido: +%d pontos, sem abandono." % referral_points)
	check_goal()
	return true

func discard(player: int) -> void:
	if active and not hands[player].is_empty():
		hands[player] = ""
		event.emit("discard", "Item descartado. A mesa foi preservada.")

func swap_sources(a: int, b: int) -> void:
	if active and a != b and a >= 0 and b >= 0 and a < sources.size() and b < sources.size():
		var temporary = sources[a]
		sources[a] = sources[b]
		sources[b] = temporary

func check_goal() -> void:
	if points >= int(phase.goal):
		if not passed:
			event.emit("goal", "Meta atingida! Pin garantido ao concluir a rodada.")
		passed = true
		if tranquil:
			finish()

func finish() -> void:
	if not active:
		return
	active = false
	ended.emit()

func candidates(content: Array) -> Array:
	return available_recipes.filter(func(recipe):return Catalog.subset(content,recipe.ingredients))
