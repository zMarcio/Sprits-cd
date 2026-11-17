extends CharacterBody2D
## Movimento e intenções apenas. Sistemas de atendimento consomem action_requested.
signal action_requested(player: CharacterBody2D, verb: String, pressed_at_usec: int)
signal action_released(player: CharacterBody2D, verb: String, released_at_usec: int)
const Controls = preload("res://scripts/jogador/controles.gd")
@export var player_id: int = 1
@export var speed: float = 170.0
@export var interaction_range: float = 76.0
var input_device: int = -1
var appearance: String = "menino"
var enabled := true
var reduced_effects := false
var external_velocity := Vector2.ZERO
var facing := "down"
var held_item: String = ""
var simulated_motion := Vector2.ZERO
var simulate_input := false
var _held_actions: Dictionary = {}
var topdown_view := false
var action_tween: Tween
var sprite: AnimatedSprite2D

func _ready() -> void:
	collision_layer = 2
	collision_mask = 3
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 13.0
	shape.shape = circle
	add_child(shape)
	sprite = AnimatedSprite2D.new()
	add_child(sprite)
	set_appearance(appearance)
	var tag := Label.new()
	tag.text = "P%d" % player_id
	if topdown_view:tag.add_theme_font_size_override("font_size",12)
	tag.position = Vector2(-24,-16) if topdown_view else Vector2(-14,-89)
	tag.add_theme_color_override("font_color", Color("65d9ea") if player_id == 1 else Color("ffc86b"))
	add_child(tag)

func set_appearance(value: String) -> void:
	appearance = value
	if not is_instance_valid(sprite):
		return
	var folder := "01_calouro" if value == "menino" else "02_caloura"
	sprite.sprite_frames = load("res://personagens/%s/animacoes.tres" % folder)
	sprite.scale = Vector2.ONE * (0.12 if topdown_view else 0.15)
	sprite.offset.y = -230.0
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.play("idle_" + facing)

func movement_input() -> Vector2:
	if simulate_input:
		return simulated_motion.limit_length(1.0)
	return Input.get_vector(Controls.action(player_id, "esquerda"), Controls.action(player_id, "direita"), Controls.action(player_id, "cima"), Controls.action(player_id, "baixo"))

func _physics_process(_delta: float) -> void:
	if not enabled:
		velocity = Vector2.ZERO
		if is_instance_valid(sprite):
			sprite.play("idle_" + facing)
		return
	var direction := movement_input()
	velocity = direction * speed + external_velocity
	if direction.y < 0:
		facing = "up"
	elif direction.y > 0:
		facing = "down"
	sprite.play(("walk_" if direction.length_squared() > 0 else "idle_") + facing)
	move_and_slide()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return
	for verb in ["interagir", "descartar", "encaminhar"]:
		var name := Controls.action(player_id, verb)
		if event.is_action_released(name):
			_held_actions.erase(verb)
			action_released.emit(self, verb, Time.get_ticks_usec())
		elif enabled and event.is_action_pressed(name) and not _held_actions.has(verb):
			_held_actions[verb] = true
			action_requested.emit(self, verb, Time.get_ticks_usec())
			animate_interaction()

func reset_inputs() -> void:
	_held_actions.clear()
	for verb in Controls.ACTIONS:
		Input.action_release(Controls.action(player_id, verb))

func animate_interaction() -> void:
	if reduced_effects or not is_instance_valid(sprite):
		return
	if action_tween != null and action_tween.is_running():
		action_tween.kill()
	sprite.scale = Vector2.ONE * (0.12 if topdown_view else 0.15)
	action_tween = create_tween()
	var base_scale := 0.12 if topdown_view else 0.15
	action_tween.tween_property(sprite,"scale",Vector2(1.08,0.92)*base_scale,0.07)
	action_tween.tween_property(sprite,"scale",Vector2.ONE * base_scale,0.10)
