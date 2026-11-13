extends RefCounted
## A* próprio com oito vizinhos, sem cortar cantos, cache versionado.
var region := Rect2i(-5, 7, 82, 36)
var cell_size := 16.0
var blocked: Dictionary = {}
var weights: Dictionary = {}
var cache: Dictionary = {}
var version := 0
var searches := 0
var cache_hits := 0
const DIRECTIONS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN, Vector2i(-1,-1), Vector2i(-1,1), Vector2i(1,-1), Vector2i(1,1)]

func configure(solid_rects: Array[Rect2]) -> void:
	blocked.clear()
	weights.clear()
	for x in range(region.position.x, region.end.x):
		for y in range(region.position.y, region.end.y):
			var cell := Vector2i(x,y)
			for rect in solid_rects:
				if rect.grow(8).has_point(world(cell)):
					blocked[cell] = true
	version += 1
	cache.clear()

func cell(point: Vector2) -> Vector2i:
	return Vector2i(roundi(point.x / cell_size), roundi(point.y / cell_size))
func world(point: Vector2i) -> Vector2:
	return Vector2(point) * cell_size
func valid(point: Vector2i) -> bool:
	return region.has_point(point) and not blocked.has(point)
func heuristic(a: Vector2i, b: Vector2i) -> float:
	var d := (a - b).abs()
	return max(d.x, d.y) + (sqrt(2.0) - 1.0) * min(d.x, d.y)
func find_cells(start: Vector2i, goal: Vector2i) -> Array:
	if not valid(start) or not valid(goal):
		return []
	var key := "%s>%s@%d" % [start, goal, version]
	if cache.has(key):
		cache_hits += 1
		return cache[key].duplicate()
	searches += 1
	var open: Array = [start]
	var closed: Dictionary = {}
	var cost: Dictionary = {start: 0.0}
	var previous: Dictionary = {}
	while not open.is_empty():
		var index := 0
		for i in range(1, open.size()):
			if cost[open[i]] + heuristic(open[i], goal) < cost[open[index]] + heuristic(open[index], goal):
				index = i
		var current: Vector2i = open[index]
		open.remove_at(index)
		if current == goal:
			var path: Array = [current]
			while previous.has(current):
				current = previous[current]
				path.push_front(current)
			cache[key] = path.duplicate()
			return path
		closed[current] = true
		for direction in DIRECTIONS:
			var next: Vector2i = current + direction
			if not valid(next) or closed.has(next):
				continue
			if direction.x != 0 and direction.y != 0 and (not valid(current + Vector2i(direction.x,0)) or not valid(current + Vector2i(0,direction.y))):
				continue
			var candidate: float = cost[current] + Vector2(direction).length() * maxf(1.0, weights.get(next, 1.0))
			if not cost.has(next) or candidate < cost[next]:
				cost[next] = candidate
				previous[next] = current
				if next not in open:
					open.append(next)
	cache[key] = []
	return []
func path(start: Vector2, goal: Vector2) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for point in find_cells(cell(start), cell(goal)):
		points.append(world(point))
	if not points.is_empty():
		points.append(goal)
	return points
func length_of(points: Array) -> float:
	var length := 0.0
	for i in range(1, points.size()):
		length += points[i - 1].distance_to(points[i])
	return length
