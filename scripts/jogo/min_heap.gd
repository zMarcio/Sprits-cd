extends RefCounted
## Heap binária própria, reconstruída somente no intervalo de urgência.
var values: Array[Dictionary] = []
func clear() -> void:
	values.clear()
func push(id: int, priority: float) -> void:
	values.append({"id": id, "priority": priority})
	var i := values.size() - 1
	while i > 0:
		var parent := (i - 1) / 2
		if values[parent].priority <= priority:
			break
		var swap = values[parent]
		values[parent] = values[i]
		values[i] = swap
		i = parent
func peek() -> int:
	return -1 if values.is_empty() else int(values[0].id)
func pop() -> int:
	if values.is_empty():
		return -1
	var id: int = values[0].id
	var last = values.pop_back()
	if not values.is_empty():
		values[0] = last
		var i := 0
		while i * 2 + 1 < values.size():
			var child := i * 2 + 1
			if child + 1 < values.size() and values[child + 1].priority < values[child].priority:
				child += 1
			if values[i].priority <= values[child].priority:
				break
			var swap = values[i]
			values[i] = values[child]
			values[child] = swap
			i = child
	return id
