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
	sprite.sprite_frames = load("res://personagens/%s/animacoes.tres" % PROFILES.get(profile, "13_praca_cartilha"))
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

func _draw() -> void:
	if anxious:
		draw_circle(Vector2(20,-57), 10, Color("ffc857"))
		draw_string(ThemeDB.fallback_font, Vector2(16,-52), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("172f3a"))
