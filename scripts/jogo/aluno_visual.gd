extends Node2D
var student_id := -1
var path: Array[Vector2] = []
var destination := Vector2(INF, INF)
var speed := 145.0
var departing := false
var anxious := false
var reduced := false
var sprite: AnimatedSprite2D
var facing := "down"
var phase_time := 0.0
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
	path.clear()
	destination = Vector2(INF, INF)
	visible = true
	var variants:Array=VARIANTS.get(profile,[PROFILES.get(profile,"13_praca_cartilha")])
	visual_folder=variants[posmod(id-1,variants.size())]
	sprite.sprite_frames = load("res://personagens/%s/animacoes.tres" % visual_folder)
	sprite.play("idle_down")

func advance(delta: float) -> bool:
	phase_time += delta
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
	if motion.y < -0.1:
		facing = "up"
	elif motion.y > 0.1:
		facing = "down"
	sprite.play(("walk_" if not path.is_empty() else "idle_") + facing)
	sprite.rotation = sin(phase_time * 9) * 0.035 if anxious and not reduced else 0.0
	queue_redraw()
	return path.is_empty()

# Ansiedade aparece no balão do pedido, sem cobrir o sprite original.
