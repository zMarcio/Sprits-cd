extends Node2D
## Apresentação do personagem. Os pés e o visual acompanham a física sem alterá-la.
signal footstep
const STEP_LENGTH := 46.0
const COLORS := { "collect": Color("8fe0e8"), "deposit": Color("adcfff"), "craft": Color("ffd16d"),
	"correct": Color("ffd16d"), "health": Color("95e3ac"), "discard": Color("c5cad8"),
	"rival": Color("87d7e5"), "error": Color("ff997c"), "take": Color("8fe0e8") }
# Alcance, elevação e compressão. A silhueta original faz o gesto sem mover a colisão.
const GESTURES := {
	"collect": Vector3(8.0, 0.5, 0.06), "take": Vector3(5.0, 5.0, 0.02),
	"deposit": Vector3(10.0, 0.0, 0.04), "craft": Vector3(2.5, 6.0, -0.05),
	"correct": Vector3(8.0, 3.0, -0.035), "health": Vector3(3.0, 2.0, 0.045),
	"discard": Vector3(5.5, 1.0, 0.02), "rival": Vector3(8.0, 1.0, -0.045),
	"error": Vector3(-6.0, -1.0, 0.075)
}
var actor: CharacterBody2D
var sprite: AnimatedSprite2D
var carried: Sprite2D
var base_scale := Vector2.ONE
var step_distance := 0.0
var foot := 1.0
var lean := 0.0
var clock := 0.0
var cue_left := 0.0
var cue := ""
var toward := Vector2.ZERO
var motes: Array[Dictionary] = []

func set_item(texture: Texture2D) -> void:
	carried.texture = texture
	carried.visible = texture != null
	if texture != null:
		carried.scale = Vector2.ONE * (23.0 / maxf(texture.get_width(), texture.get_height()))

func react(kind: String, direction: Vector2) -> void:
	cue = kind
	toward = direction
	cue_left = 0.36

func advance(delta: float, movement: Vector2, direction: Vector2) -> void:
	var reduced: bool = actor.reduced_effects
	clock += delta
	cue_left = maxf(0, cue_left - delta)
	var walking := movement.length() > 0.08 and not direction.is_zero_approx()
	# Vento, parede e pausa não geram passos fantasmas.
	if walking and movement.dot(direction) > 0:
		step_distance += minf(movement.length(), actor.speed * delta)
		if step_distance >= STEP_LENGTH:
			step_distance = fmod(step_distance, STEP_LENGTH)
			foot *= -1.0
			footstep.emit()
			if not reduced:
				motes.append({"at": Vector2(foot * 6, 1), "age": 0.0})
	elif direction.is_zero_approx():
		step_distance = STEP_LENGTH * 0.48
	if reduced:
		motes.clear()
	else:
		for i in range(motes.size() - 1, -1, -1):
			motes[i].at -= movement
			motes[i].age += delta
			if motes[i].age >= 0.24:
				motes.remove_at(i)
	var pose: String = ("walk_" if walking else "idle_") + actor.facing
	sprite.play(pose)
	if walking:
		# Os sprites originais alternam apoio e passagem para cada pé.
		sprite.pause()
		sprite.frame = (0 if foot > 0.0 else 2) + int(step_distance >= STEP_LENGTH * 0.48)
	var wind_lean: float = clampf(actor.external_velocity.x / 1200.0, -0.045, 0.045)
	lean = move_toward(lean, direction.x * 0.075 + wind_lean, delta * 1.3)
	var pulse := sin(cue_left / 0.36 * PI)
	var gesture: Vector3 = GESTURES.get(cue, Vector3.ZERO)
	var reach := toward * gesture.x * pulse
	var stretch := gesture.z * pulse
	var bob := sin(step_distance / STEP_LENGTH * PI) * 1.4 if walking else sin(clock * 3.0) * 0.43
	sprite.rotation = 0.0 if reduced else lean + reach.x * 0.009
	sprite.position = Vector2.ZERO if reduced else Vector2(reach.x, reach.y - bob - gesture.y * pulse)
	sprite.scale = base_scale if reduced else base_scale * Vector2(1.0 + stretch * 0.55, 1.0 - stretch)
	var side := -1 if direction.x < -0.15 else 1
	if absf(direction.x) > 0.15:
		carried.position.x = 16.0 * side
	carried.position.y = -17.0 + sprite.position.y * 0.6
	queue_redraw()

func _draw() -> void:
	if not actor.topdown_view:
		return
	draw_set_transform(Vector2(1, 1), 0, Vector2(1, 0.36))
	draw_circle(Vector2.ZERO, 14, Color(0.045, 0.11, 0.13, 0.27), true, -1.0, true)
	draw_circle(Vector2.ZERO, 9, Color(0.045, 0.11, 0.13, 0.18), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	for mote in motes:
		var life: float = 1.0 - mote.age / 0.24
		draw_rect(Rect2(mote.at + Vector2(0, -mote.age * 9), Vector2.ONE * (2.5 + 2.0 * life)), Color(0.98, 0.87, 0.59, life * 0.65))
	if cue_left > 0.0 and not actor.reduced_effects:
		var color: Color = COLORS.get(cue, Color.WHITE)
		var fraction := cue_left / 0.36
		draw_arc(Vector2(0, 1), 14.0 + (1.0 - fraction) * 11.0, 0, TAU, 26, Color(color, fraction * 0.7), 1.8, true)
