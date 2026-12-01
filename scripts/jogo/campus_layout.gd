extends RefCounted
## Planta única para desenho, colisões, câmera e destinos dos atores.
const WORK := Rect2(48,320,1056,300)
const SPOTS := [Vector2(144,350),Vector2(496,350),Vector2(848,350)]
const ENTRANCE := Vector2(576,144)
const ENTRANCE_CLEAR := Vector2(576,184)
const SPAWNS := [ENTRANCE]
const QUEUE_STEP := 56.0
## Corredor superior de mão dupla (DEC-92): a faixa de baixo leva do portal às filas e a de
## cima leva à porta de saída no fim do corredor, à direita. Desenho e caminhada usam estas funções.
const ENTRY_LANE_Y := 177.0
const EXIT_LANE_Y := 164.0
const DOOR_IN_X := 568.0
const EXIT_DOOR := Vector2(1138, EXIT_LANE_Y)
const EXIT_FADE_X := 1106.0
const LANE_OFFSET := 6.0
const BAY_LANE_Y := 254.0

static func lane_x(queue: int) -> float:
	return SPOTS[queue].x

static func queue_of(position: Vector2) -> int:
	var found := 0
	for queue in SPOTS.size():
		if SPOTS[queue].x <= position.x + LANE_OFFSET + 1.0:
			found = queue
	return found

static func entry_path(start: Vector2, queue: int, goal: Vector2) -> Array[Vector2]:
	# Portal -> faixa de entrada -> desce pelo acesso da fila -> passa por trás da fila até a vaga.
	var down := lane_x(queue) - LANE_OFFSET
	var points: Array[Vector2] = []
	if absf(start.y - goal.y) < 1.0:
		points.append(goal)
		return points
	if start.y < ENTRY_LANE_Y - 0.5:
		points.append(Vector2(DOOR_IN_X, ENTRY_LANE_Y))
	if start.y <= ENTRY_LANE_Y + 0.5:
		points.append(Vector2(down, ENTRY_LANE_Y))
	points.append(Vector2(down, BAY_LANE_Y))
	if absf(goal.x - down) > 0.5:
		points.append(Vector2(goal.x, BAY_LANE_Y))
	points.append(goal)
	return points

static func exit_path(start: Vector2) -> Array[Vector2]:
	# Por trás da fila -> sobe pelo acesso -> faixa de saída do corredor -> porta à direita.
	var points: Array[Vector2] = []
	if start.y > ENTRY_LANE_Y + 0.5:
		var up := lane_x(queue_of(start)) + LANE_OFFSET
		if start.y > BAY_LANE_Y:
			points.append(Vector2(start.x, BAY_LANE_Y))
		points.append(Vector2(up, minf(start.y, BAY_LANE_Y)))
		points.append(Vector2(up, EXIT_LANE_Y))
	else:
		points.append(Vector2(start.x, EXIT_LANE_Y))
	points.append(EXIT_DOOR)
	return points

static func queue_position(queue: int, index: int) -> Vector2:
	return Vector2(SPOTS[queue].x+index*QUEUE_STEP,276)
static func stock_position(index:int,count:int) -> Vector2:
	return Vector2(576+(index-(count-1)*.5)*128,568)
static func stock_rect(index:int,count:int) -> Rect2:
	return Rect2(stock_position(index,count)-Vector2(60,28),Vector2(120,56))
static func source_position(index:int,groups:Array) -> Vector2:
	for i in groups.size():
		var slot:int=groups[i].find(index)
		if slot>=0:return stock_position(i,groups.size())+Vector2((slot-(groups[i].size()-1)*.5)*36,0)
	return Vector2(INF,INF)
static func table_position(index:int,cooperative:bool) -> Vector2:
	return Vector2(432+index*304,456) if cooperative else Vector2(576,456)
static func table_rect(index:int,cooperative:bool) -> Rect2:
	return Rect2(table_position(index,cooperative)-Vector2(60,26),Vector2(120,52))
static func theme(index:int) -> Dictionary:
	return [
		{"name":"BIBLIOTECA CENTRAL","floor":"cbb289","tile":"b59a70","wall":"254968","accent":"5ec4de","light":"f4e9c9"},
		{"name":"PARQUE ESPORTIVO","floor":"b8c2ae","tile":"9fac96","wall":"2d5a4c","accent":"f7c65f","light":"e3efd2"},
		{"name":"ESPAÇO CULTURAL","floor":"c98762","tile":"b06f4c","wall":"613942","accent":"f6b36b","light":"f3d2a2"},
		{"name":"FESTIVAL NO CAMPUS","floor":"cfc0a1","tile":"b8a786","wall":"325358","accent":"ffd166","light":"f7ebd0"}
	][index]
static func props(index:int) -> Array:
	match index:
		0:return [
			{"kind":"shelf","rect":Rect2(88,384,112,92),"solid":true},
			{"kind":"shelf","rect":Rect2(952,384,112,92),"solid":true},
			{"kind":"reading","rect":Rect2(248,392,76,56),"solid":true},
			{"kind":"plant","rect":Rect2(84,532,40,40),"solid":true},
			{"kind":"plant","rect":Rect2(1028,532,40,40),"solid":true}]
		1:return [
			{"kind":"court","rect":Rect2(88,376,220,164),"solid":false},
			{"kind":"water","rect":Rect2(332,386,32,38),"solid":true},
			{"kind":"bench","rect":Rect2(1020,464,44,128),"solid":true},
			{"kind":"stall","rect":Rect2(900,384,164,64),"solid":true},
			{"kind":"plant","rect":Rect2(88,562,36,36),"solid":true}]
		2:return [
			{"kind":"stage","rect":Rect2(88,374,220,174),"solid":false},
			{"kind":"instruments","rect":Rect2(112,396,160,44),"solid":true},
			{"kind":"cordel","rect":Rect2(108,466,168,38),"solid":true},
			{"kind":"exhibition","rect":Rect2(1010,380,58,146),"solid":true},
			{"kind":"plant","rect":Rect2(1028,560,36,36),"solid":true}]
		_:return [
			{"kind":"tree","rect":Rect2(88,398,104,104),"solid":true},
			{"kind":"bench","rect":Rect2(242,400,84,34),"solid":true},
			{"kind":"stall","rect":Rect2(920,388,144,60),"solid":true},
			{"kind":"flowers","rect":Rect2(96,532,48,40),"solid":true},
			{"kind":"flowers","rect":Rect2(1016,528,48,40),"solid":true}]
static func walls() -> Array[Rect2]:
	return [Rect2(48,320,1056,34),Rect2(48,608,1056,12),Rect2(48,320,12,300),Rect2(1092,320,12,128),Rect2(1092,512,12,108)]
static func solids(index:int,cooperative:bool,groups:Array) -> Array[Rect2]:
	var result:Array[Rect2]=walls()
	for i in (2 if cooperative else 1):result.append(table_rect(i,cooperative))
	for i in groups.size():result.append(stock_rect(i,groups.size()))
	for prop in props(index):
		if prop.solid:result.append(prop.rect)
	return result

static func stock_top(index:int,count:int) -> Rect2:
	return Rect2(stock_position(index,count)-Vector2(56,24),Vector2(112,48))
static func source_slot_rect(index:int,groups:Array) -> Rect2:
	return Rect2(source_position(index,groups)-Vector2(17,20),Vector2(34,40))
static func dispatch_counter() -> Rect2:
	return Rect2(48,294,1056,64)
static func dispatch_wall_segments() -> Array[Rect2]:
	var counter:Rect2=dispatch_counter()
	var segments:Array[Rect2]=[]
	var start:float=counter.position.x
	for q in SPOTS.size():
		var opening:Rect2=delivery_rect(q)
		segments.append(Rect2(start,counter.position.y,opening.position.x-start,counter.size.y))
		start=opening.end.x
	segments.append(Rect2(start,counter.position.y,counter.end.x-start,counter.size.y))
	return segments
static func delivery_position(queue:int) -> Vector2:
	return Vector2(SPOTS[queue].x,330)
static func delivery_rect(queue:int) -> Rect2:
	return Rect2(delivery_position(queue)-Vector2(56,36),Vector2(112,64))
