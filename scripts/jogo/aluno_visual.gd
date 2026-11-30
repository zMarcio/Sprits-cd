extends Node2D
const Layout = preload("res://scripts/jogo/campus_layout.gd")
var student_id := -1
var path: Array[Vector2] = []
var destination := Vector2(INF, INF)
var speed := 145.0
var departing := false
var entering := false
var anxious := false
var reduced := false
var sprite: AnimatedSprite2D
var facing := "down"
var phase_time := 0.0
var reaction_left := 0.0
var welcomed := false
var visual_folder := ""
const VARIANTS := {"medicina":["05_medicina_livro","07_medicina_oculos"],"educacao_fisica":["08_esporte_bola","09_esporte_garrafa","10_esporte_toalha"],"padrao":["11_praca_maca","12_praca_cha","13_praca_cartilha"],"artes_design":["14_artes_pincel","15_design_cordel","16_cultura_sanfona"]}
const PROFILES := {"medicina":"05_medicina_livro", "direito":"06_direito", "padrao":"13_praca_cartilha", "educacao_fisica":"09_esporte_garrafa", "artes_design":"15_design_cordel", "rival":"04_veterano"}

func _ready() -> void:
	sprite = AnimatedSprite2D.new()
	sprite.scale = Vector2.ONE * 0.12
	sprite.offset.y = -230
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)

func configure(id: int, profile: String, is_anxious: bool) -> void:
	student_id = id
	anxious = is_anxious
	departing = false
	entering = false
	modulate.a = 1.0
	reaction_left = 0.0
	phase_time = posmod(id, 9) * 0.42
	facing = "down"
	sprite.position = Vector2.ZERO
	sprite.rotation = 0.0
	path.clear()
	destination = Vector2(INF, INF)
	visible = true
	sprite.flip_h = false
	sprite.speed_scale = 1.0
	var variants:Array=VARIANTS.get(profile,[PROFILES.get(profile,"13_praca_cartilha")])
	visual_folder=variants[posmod(id-1,variants.size())]
	sprite.sprite_frames = load("res://personagens/%s/animacoes.tres" % visual_folder)
	sprite.play("idle_down")

func advance(delta: float) -> bool:
	phase_time += delta
	reaction_left = maxf(0, reaction_left - delta)
	var previous := position
	var budget := speed * delta
	var motion := Vector2.ZERO
	while not path.is_empty() and budget > 0:
		var difference: Vector2 = path[0] - position
		var distance := difference.length()
		if distance < 0.01:
			path.pop_front()
			continue
		var step := minf(distance, budget)
		motion = difference.normalized()
		position += motion * step
		budget -= step
		if step >= distance:
			path.pop_front()
	if absf(motion.x) > absf(motion.y):
		facing = "down"
		sprite.flip_h = motion.x < 0
	elif motion.y < -0.1:
		facing = "up"
		sprite.flip_h = false
	elif motion.y > 0.1:
		facing = "down"
		sprite.flip_h = false
	var walking := position.distance_squared_to(previous) > 0.01
	if entering:
		modulate.a = clampf((position.y - Layout.ENTRANCE.y) / (Layout.ENTRANCE_CLEAR.y - Layout.ENTRANCE.y), 0.0, 1.0)
		if position.y >= Layout.ENTRANCE_CLEAR.y:
			entering = false
			modulate.a = 1.0
	elif departing and position.y >= Layout.EXIT_INNER.y - 30.0:
		modulate.a = clampf((Layout.EXIT_OUTER.x - position.x) / (Layout.EXIT_OUTER.x - Layout.EXIT_INNER.x), 0.0, 1.0)
	var animation_name := ("walk_" if walking else "idle_") + facing
	if sprite.animation != animation_name or not sprite.is_playing():
		sprite.play(animation_name)
	sprite.speed_scale = 1.25 if departing else clampf(speed / 145.0, 0.65, 1.25)
	var wave := sin(reaction_left / 0.55 * PI)
	sprite.rotation = 0 if reduced else (sin(phase_time * 7.0) * 0.025 if anxious else motion.x * 0.045) + (0.06 * signf(motion.x) if departing and absf(motion.x) > absf(motion.y) else 0.0)
	sprite.position.y = 0 if reduced else (-absf(sin(phase_time * 15.0)) * 1.3 if walking else sin(phase_time * 2.3) * 0.38) - wave * 4.0
	queue_redraw()
	return path.is_empty()

func acknowledge(care: bool) -> void:
	welcomed = care
	reaction_left = 0.55
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2(1, 2), 0, Vector2(1, 0.34))
	draw_circle(Vector2.ZERO, 13, Color(0.04, 0.09, 0.12, 0.25), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	if reaction_left > 0 and not reduced:
		var color := Color("95e3ac") if welcomed else Color("ffd16d")
		var spread := 16.0 + (0.55 - reaction_left) * 17.0
		for side in [-1, 1]:
			draw_rect(Rect2(Vector2(side * spread, -49.0), Vector2(3, 3)), Color(color, reaction_left / 0.55))
