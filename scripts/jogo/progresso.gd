extends RefCounted
var path := "user://campanha.cfg"
var backup := "user://campanha.backup.cfg"
var progress: Dictionary = {"normal": {}, "tranquilo": {}}
var options: Dictionary = {"scale": 1.0, "colorblind": false, "reduced": false, "music": 0.65, "effects": 0.8, "dialogue": 0.8, "bindings": {}}
var notice := ""
var pending := false
const VERSION := 1

func valid_record(record: Variant) -> bool:
	return record is Dictionary and record.has_all(["passed", "best"]) and record.passed is bool and record.best is int and record.best >= 0

func valid(config: ConfigFile) -> bool:
	if config.get_value("meta", "version", 0) != VERSION:
		return false
	for mode in ["normal", "tranquilo"]:
		var result = config.get_value("progress", mode, null)
		if not result is Dictionary:
			return false
		for key in result:
			if not key is String or key not in ["0","1","2","3"] or not result[key] is Dictionary:
				return false
			if not valid_record(result[key]):
				return false
	return true

func load_save() -> void:
	var config := ConfigFile.new()
	var original_exists := FileAccess.file_exists(path)
	if config.load(path) != OK or not valid(config):
		config = ConfigFile.new()
		if config.load(backup) == OK and valid(config):
			notice = "Save recuperado da cópia de segurança."
		elif original_exists or FileAccess.file_exists(backup):
			notice = "Não foi possível ler o progresso. Arquivos preservados; sessão temporária iniciada."
			return
		else:
			return
	for mode in progress:
		progress[mode] = config.get_value("progress", mode, {})
	var saved = config.get_value("options", "all", {})
	if saved is Dictionary:
		for key in options:
			if saved.has(key) and typeof(saved[key]) == typeof(options[key]):
				options[key] = saved[key]
	options.scale = clampf(options.scale, 1.0, 1.5)
	for key in ["music", "effects", "dialogue"]:
		options[key] = clampf(options[key], 0.0, 1.0)

func save() -> Error:
	var config := ConfigFile.new()
	config.set_value("meta", "version", VERSION)
	for mode in progress:
		config.set_value("progress", mode, progress[mode])
	config.set_value("options", "all", options)
	if not valid(config):
		pending = true
		return ERR_INVALID_DATA
	var temp := path + ".tmp"
	var error := config.save(temp)
	if error != OK:
		pending = true
		return error
	var verification := ConfigFile.new()
	if verification.load(temp) != OK or not valid(verification):
		pending = true
		return ERR_FILE_CORRUPT
	# Atualizar backup só a partir de conteúdo validado.
	var old := ConfigFile.new()
	if FileAccess.file_exists(path) and (old.load(path) != OK or not valid(old)):
		# Preservar evidência corrompida antes de qualquer gravação recuperada.
		if not FileAccess.file_exists(path + ".corrompido"):
			error = DirAccess.copy_absolute(path, path + ".corrompido")
			if error != OK:
				pending = true
				return error
	if old.load(path) == OK and valid(old):
		error = DirAccess.copy_absolute(path, backup)
		if error != OK:
			pending = true
			return error
	error = DirAccess.rename_absolute(temp, path)
	pending = error != OK
	if not pending and not FileAccess.file_exists(backup):
		DirAccess.copy_absolute(path, backup)
	return error

func complete(mode: String, phase: int, points: int, passed: bool) -> Error:
	if mode not in ["normal", "tranquilo"] or phase < 0 or phase > 3:
		pending = true
		return ERR_INVALID_PARAMETER
	var key := str(phase)
	var previous = progress[mode].get(key, {})
	var best := 0
	var already_passed := false
	if previous is Dictionary:
		if previous.get("best") is int:
			best = maxi(0, previous.best)
		if previous.get("passed") is bool:
			already_passed = previous.passed
	progress[mode][key] = {"best":maxi(maxi(0,points),best), "passed":passed or already_passed}
	return save()

func unlocked(mode: String) -> Array[int]:
	# BFS da campanha; só expandir a partir de fases realmente concluídas.
	var queue: Array[int] = [0]
	var visited: Array[int] = []
	while not queue.is_empty():
		var phase: int = queue.pop_front()
		if phase in visited:
			continue
		visited.append(phase)
		if phase < 3 and is_passed(mode, phase):
			queue.append(phase + 1)
	return visited

func is_passed(mode: String, phase: int) -> bool:
	return progress[mode].get(str(phase), {}).get("passed", false)
