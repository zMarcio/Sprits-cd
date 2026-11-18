extends Control
## Passeio sobre a capa 2D: enquadramento, atmosfera e primeiro plano independentes.
const BACKGROUND = preload("res://assets/ui/menu/campus_pixel_v2.png")
const SHOT_SECONDS := 14.0
# As coordenadas descrevem pontos da ilustração, não posições nas fases jogáveis.
const SHOTS := [
	{"focus": Vector2(0.50, 0.50), "zoom": 1.02, "screen": Vector2(0.50, 0.50)},
	{"focus": Vector2(0.43, 0.34), "zoom": 1.30, "screen": Vector2(0.66, 0.46)},
	{"focus": Vector2(0.75, 0.30), "zoom": 1.34, "screen": Vector2(0.71, 0.45)},
	{"focus": Vector2(0.89, 0.65), "zoom": 1.28, "screen": Vector2(0.79, 0.53)},
	{"focus": Vector2(0.56, 0.63), "zoom": 1.20, "screen": Vector2(0.67, 0.51)}
]
var reduced := false
var motion_paused := false
var elapsed := 0.0
var hero: AnimatedSprite2D
var atmosphere: ShaderMaterial
var view_rect := Rect2()
var frame := Rect2(0, 0, 1152, 720)
var veil: ColorRect

func _ready() -> void:
	size = Vector2(1152, 720)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# A filtragem linear evita saltos de um pixel durante os movimentos subpixel lentos.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_build_atmosphere()
	hero = AnimatedSprite2D.new()
	var appearance := "02_caloura" if SessaoJogador.p1_appearance == "menina" else "01_calouro"
	hero.sprite_frames = load("res://personagens/%s/animacoes.tres" % appearance)
	hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero.animation = &"idle_up" if reduced else &"walk_up"
	if not reduced:
		hero.play()
		hero.speed_scale = 0.48
	add_child(hero)
	_update_presentation()
	set_process(not reduced)

func set_frame(rect: Rect2) -> void:
	frame = rect
	veil.position = rect.position
	veil.size = rect.size
	_update_presentation()

func set_motion_paused(value: bool) -> void:
	motion_paused = value
	if reduced:
		return
	if value:
		hero.pause()
	else:
		hero.play()

func _process(delta: float) -> void:
	if motion_paused:
		return
	elapsed += delta
	_update_presentation()

func camera_rect(at_time: float) -> Rect2:
	var clock := fposmod(at_time, SHOT_SECONDS * SHOTS.size())
	var index := int(clock / SHOT_SECONDS)
	var next := (index + 1) % SHOTS.size()
	# Três segundos de contemplação, seguidos de onze segundos de deslocamento.
	var fraction := clampf((fmod(clock, SHOT_SECONDS) - 3.0) / 11.0, 0.0, 1.0)
	# Smootherstep: velocidade e aceleração chegam a zero nos dois extremos.
	var blend := fraction * fraction * fraction * (fraction * (fraction * 6.0 - 15.0) + 10.0)
	# Interpolar retângulos já limitados evita trancos ao encostar nas bordas da arte.
	var start := _shot_rect(index)
	var finish := _shot_rect(next)
	return Rect2(start.position.lerp(finish.position, blend), start.size.lerp(finish.size, blend))

func _shot_rect(index: int) -> Rect2:
	var zoom: float = SHOTS[index].zoom
	var focal: Vector2 = SHOTS[index].focus
	var target: Vector2 = SHOTS[index].screen
	var ratio := maxf(frame.size.x / BACKGROUND.get_width(), frame.size.y / BACKGROUND.get_height())
	var extent := BACKGROUND.get_size() * ratio * zoom
	var origin := size * target - extent * focal
	origin.x = clampf(origin.x, frame.end.x - extent.x, frame.position.x)
	origin.y = clampf(origin.y, frame.end.y - extent.y, frame.position.y)
	return Rect2(origin, extent)

func _update_presentation() -> void:
	view_rect = camera_rect(0.0 if reduced else elapsed)
	var home := camera_rect(0.0)
	var drift := view_rect.position - home.position
	# O primeiro plano responde menos à câmera: paralaxe de profundidade.
	hero.position = Vector2(700, 630) + drift * Vector2(0.10, 0.035)
	hero.scale = Vector2.ONE * (0.36 + (view_rect.size.y / home.size.y - 1.0) * 0.07)
	# A câmera passa pelo primeiro plano antes de mostrar os ambientes de perto.
	# Retirar o protagonista dos close-ups evita que ele pareça andar sobre jardins.
	var zoom := view_rect.size.y / home.size.y * 1.02
	hero.modulate.a = 1.0 - smoothstep(1.06, 1.22, zoom)
	if not reduced:
		hero.position.y += sin(elapsed * 1.5) * 1.5
	atmosphere.set_shader_parameter("travel_time", 0.0 if reduced else elapsed)
	queue_redraw()

func _build_atmosphere() -> void:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
render_mode unshaded;
uniform float travel_time = 0.0;
void fragment() {
	vec2 center = (UV - vec2(0.53, 0.44)) * vec2(1.0, 0.78);
	float edge = smoothstep(0.30, 0.68, length(center));
	float bands = sin(UV.x * 13.0 + UV.y * 5.0 + travel_time * 0.035) * 0.5 + 0.5;
	float rays = pow(bands, 7.0) * 0.045 * (1.0 - UV.y);
	vec3 tint = mix(vec3(0.025, 0.065, 0.12), vec3(1.0, 0.87, 0.60), clamp(rays * 20.0, 0.0, 1.0));
	COLOR = vec4(tint, edge * 0.17 + rays);
}
"""
	atmosphere = ShaderMaterial.new()
	atmosphere.shader = shader
	veil = ColorRect.new()
	veil.size = size
	veil.material = atmosphere
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)

func _draw() -> void:
	if view_rect.size == Vector2.ZERO:
		return
	draw_texture_rect(BACKGROUND, view_rect, false)
	# Sombra de contato em três bordas leves; acompanha o personagem e sua escala.
	var feet := hero.position + Vector2(0, 222 * hero.scale.y)
	draw_set_transform(feet, 0, Vector2(1, 0.24))
	for i in range(3, 0, -1):
		draw_circle(Vector2.ZERO, 21.0 + i * 5.0, Color(0.025, 0.06, 0.10, 0.065 * hero.modulate.a))
	draw_set_transform(Vector2.ZERO)
	if reduced:
		return
	for i in 22:
		var near := i % 3 == 0
		var speed := 15.0 if near else 5.0
		var x := fposmod(i * 73.0 + elapsed * speed + view_rect.position.x * 0.12, 1140.0)
		var y := 120.0 + fposmod(i * 47.0 + elapsed * speed * 0.35, 565.0)
		var radius := 2.1 if near else 0.9
		var alpha := (0.20 if near else 0.30) * (0.65 + sin(elapsed * 0.5 + i) * 0.25)
		draw_circle(Vector2(x, y + sin(elapsed * 0.35 + i) * 7), radius, Color(1, 0.91, 0.60, alpha))
	# As aves ficam no plano distante, seguindo o enquadramento do céu.
	for i in 3:
		var normalized := Vector2(0.48 + fposmod(i * 0.11 + elapsed * 0.009, 0.46), 0.055 + i * 0.014)
		var point := view_rect.position + normalized * view_rect.size
		var wing := -2.5 if sin(elapsed * 4 + i) > 0 else 1.0
		draw_polyline(PackedVector2Array([point + Vector2(-4, wing), point, point + Vector2(4, wing)]), Color("fff7e4"), 1.5, true)
