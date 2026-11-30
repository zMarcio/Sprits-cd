extends Control
## Percurso desenhado sobre a ilustração, usando a mesma curva para trilha e caminhada.
const Visual = preload("res://scripts/ui/festival_estilo.gd")
const ART = preload("res://assets/ui/menu/campus_mapa_unifor.png")
const CAST := [preload("res://personagens/01_calouro/animacoes.tres"), preload("res://personagens/02_caloura/animacoes.tres")]
const STOPS := [Vector2(231, 552), Vector2(411, 296), Vector2(649, 527), Vector2(792, 269)]
const WAYPOINTS := [
	[Vector2(329, 557), Vector2(403, 527), Vector2(387, 444), Vector2(420, 393), Vector2(478, 341), Vector2(463, 315)],
	[Vector2(492, 319), Vector2(535, 369), Vector2(509, 430), Vector2(521, 486), Vector2(568, 521)],
	[Vector2(744, 539), Vector2(808, 506), Vector2(815, 452), Vector2(849, 378), Vector2(818, 324)]
]
var unlocked: Array[int] = []
var reduced := false
var tracks: Array[Curve2D] = []
var avatar: AnimatedSprite2D
var reached := 0
var walk: Tween
var destination := -1
var arrival := 0.0
var ripple: Tween

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in WAYPOINTS.size():
		var stops: Array = [STOPS[i]] + WAYPOINTS[i] + [STOPS[i + 1]]
		var curve := Curve2D.new()
		for p in stops.size():
			var tangent: Vector2 = (stops[mini(p + 1, stops.size() - 1)] - stops[maxi(0, p - 1)]) * 0.16
			curve.add_point(stops[p], -tangent, tangent)
		tracks.append(curve)
	avatar = AnimatedSprite2D.new()
	avatar.sprite_frames = CAST[1 if SessaoJogador.p1_appearance == "menina" else 0]
	avatar.animation = &"idle_down"
	avatar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	avatar.scale = Vector2.ONE * 0.18
	avatar.z_index = 2
	add_child(avatar)
	place(reached)
	queue_redraw()

func place(index: int) -> void:
	reached = index
	avatar.position = STOPS[index] - Vector2(0, 53)
	avatar.play(&"idle_down")

func walk_to(index: int) -> void:
	if not index in unlocked:
		return
	if walk and walk.is_running():
		if destination == index:
			return
		walk.kill()
		place(reached)
	if reduced or index == reached:
		place(index)
		return
	walk = create_tween()
	destination = index
	var step := 1 if index > reached else -1
	for start in range(reached, index, step):
		var end := start + step
		var curve := tracks[mini(start, end)]
		var length := curve.get_baked_length()
		var direction := &"walk_up" if STOPS[end].y < STOPS[start].y else &"walk_down"
		walk.tween_callback(avatar.play.bind(direction))
		walk.tween_method(_move.bind(curve), 0.0 if step > 0 else length, length if step > 0 else 0.0, clampf(length / 320.0, 0.55, 1.48)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		walk.tween_callback(_arrive.bind(end))

func _arrive(index: int) -> void:
	place(index)
	if ripple and ripple.is_running():
		ripple.kill()
	_set_arrival(1.0)
	ripple = create_tween()
	ripple.tween_method(_set_arrival, 1.0, 0.0, 0.5)

func _set_arrival(value: float) -> void:
	arrival = value
	queue_redraw()

func _move(offset: float, curve: Curve2D) -> void:
	avatar.position = curve.sample_baked(offset, true) - Vector2(0, 53)

func _draw() -> void:
	draw_texture_rect(ART, Rect2(0, 0, 1152, 720), false)
	for i in tracks.size():
		var open := i + 1 in unlocked
		var curve := tracks[i]
		var points := curve.get_baked_points()
		draw_polyline(points, Color(0.05, 0.13, 0.17, 0.64), 13, true)
		if open:
			draw_polyline(points, Color("e9b95b"), 8, true)
		for distance in range(14, int(curve.get_baked_length()) - 14, 17):
			var center := curve.sample_baked(distance)
			draw_circle(center, 2.7, Visual.PAPER if open else Color("c5c9b9"), true, -1.0, true)
	if arrival > 0.0:
		draw_arc(STOPS[reached], 30.0 + (1.0 - arrival) * 26.0, 0, TAU, 48, Color(Visual.GOLD, arrival), 3, true)
