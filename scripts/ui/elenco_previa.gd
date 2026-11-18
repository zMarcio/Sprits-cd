extends Control
## Prévia dos dois protagonistas originais, sem criar novos personagens jogáveis.
const FRAMES := [preload("res://personagens/01_calouro/animacoes.tres"), preload("res://personagens/02_caloura/animacoes.tres")]
var reduced := false
var cooperative := false
var appearance := 0
var actors: Array[AnimatedSprite2D] = []
var elapsed := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y = 190
	for index in 2:
		var actor := AnimatedSprite2D.new()
		actor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		actor.scale = Vector2.ONE * 0.35
		add_child(actor)
		actors.append(actor)
	update_team(appearance, cooperative)
	resized.connect(_position_actors)
	set_process(not reduced)

func update_team(selected: int, duo: bool) -> void:
	appearance = selected
	cooperative = duo
	if actors.is_empty():
		return
	for index in 2:
		var actor := actors[index]
		var frames: SpriteFrames = FRAMES[(appearance + index) % 2]
		if actor.sprite_frames != frames:
			actor.sprite_frames = frames
		actor.animation = &"idle_down" if reduced else &"walk_down"
		if not reduced:
			actor.play()
			actor.speed_scale = 0.45
	actors[1].visible = duo
	_position_actors()
	queue_redraw()

func _position_actors() -> void:
	for index in actors.size():
		var x := size.x * (0.31 if index == 0 else 0.72) if cooperative else size.x * 0.5
		actors[index].position = Vector2(x, 95)
		if not reduced:
			actors[index].position.y += sin(elapsed * 1.4 + index * 1.8) * 2

func _process(delta: float) -> void:
	elapsed += delta
	_position_actors()
	queue_redraw()

func _draw() -> void:
	var center := Vector2(size.x * 0.5, 159)
	draw_set_transform(center + Vector2(0, 5), 0, Vector2(1, 0.22))
	draw_circle(Vector2.ZERO, size.x * 0.43, Color("0e2335"))
	draw_set_transform(center, 0, Vector2(1, 0.22))
	draw_circle(Vector2.ZERO, size.x * 0.43, Color("203e4d"))
	draw_arc(Vector2.ZERO, size.x * 0.43, 0, TAU, 64, Color("5e8089"), 2, true)
	draw_set_transform(Vector2.ZERO)
	for index in (2 if cooperative else 1):
		if index >= actors.size():
			continue
		draw_set_transform(Vector2(actors[index].position.x, 173), 0, Vector2(1, 0.22))
		for ring in range(3, 0, -1):
			draw_circle(Vector2.ZERO, 19.0 + ring * 4, Color(0.01, 0.03, 0.06, 0.10))
	draw_set_transform(Vector2.ZERO)
