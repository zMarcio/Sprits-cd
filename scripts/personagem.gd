extends CharacterBody2D
## Cena reutilizável. Desative controlavel para usar como NPC.
@export var velocidade: float = 170.0
@export var controlavel: bool = true
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var direcao_visual: String = "down"

func _ready() -> void:
	preparar_controles()
	sprite.play("idle_down")

func preparar_controles() -> void:
	var controles := {
		"personagem_esquerda": [KEY_A, KEY_LEFT],
		"personagem_direita": [KEY_D, KEY_RIGHT],
		"personagem_cima": [KEY_W, KEY_UP],
		"personagem_baixo": [KEY_S, KEY_DOWN]
	}
	for acao in controles:
		if InputMap.has_action(acao):
			continue
		InputMap.add_action(acao)
		for codigo in controles[acao]:
			var evento := InputEventKey.new()
			evento.physical_keycode = codigo
			InputMap.action_add_event(acao, evento)

func _physics_process(_delta: float) -> void:
	if not controlavel:
		return
	var eixo := Input.get_vector("personagem_esquerda", "personagem_direita", "personagem_cima", "personagem_baixo")
	velocity = eixo * velocidade
	if eixo.y < 0.0:
		direcao_visual = "up"
	elif eixo.y > 0.0:
		direcao_visual = "down"
	sprite.play(("walk_" if eixo != Vector2.ZERO else "idle_") + direcao_visual)
	move_and_slide()
