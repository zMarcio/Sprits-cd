extends Node2D
## Janela passa-pratos. Efeitos são cosméticos; pontuação/consumo pertencem à rodada.
const Decor=preload("res://scripts/jogo/campus_decor.gd")
const Layout=preload("res://scripts/jogo/campus_layout.gd")
const KIT_SECONDS:=0.4
var game
var queue_index:=0
var accepted_flash:=0.0
var rejected_flash:=0.0
var effects:Array[Dictionary]=[]
func accept(kit:String) -> void:
	effects.append({"kit":kit,"elapsed":0.0})
	accepted_flash=0.9
	rejected_flash=0
	queue_redraw()
func reject() -> void:
	rejected_flash=0.65
	queue_redraw()
func advance(delta:float) -> void:
	accepted_flash=maxf(0,accepted_flash-delta)
	rejected_flash=maxf(0,rejected_flash-delta)
	for effect in effects:effect.elapsed+=delta
	effects=effects.filter(func(effect):return effect.elapsed<KIT_SECONDS)
	queue_redraw()
func display_state() -> String:
	if accepted_flash>0:return "ENTREGUE ✓"
	if rejected_flash>0:return "RECUSADO !"
	var state=game.round_state
	if state.queues[queue_index].is_empty():return "SEM ALUNOS"
	var student:Dictionary=state.students[state.queues[queue_index][0]]
	if not student.get("ready_for_delivery",false):return "A CAMINHO"
	if state.health_enabled and state.phase.id>=1 and student.patience/state.phase.patience<=state.critical_fraction:return "ACOLHER"
	return "ENTREGAR"
func _draw() -> void:
	if game==null or game.round_state==null:return
	var r:Rect2=Layout.delivery_rect(queue_index)
	Decor.box(self,Rect2(-48,-28,96,48),Color("16363c"),3)
	game.board.image(self,"res://assets/gameplay/entrega/janela_base.tres",Rect2(r.position-position,r.size))
	var tint:=Color("7ebaaa")
	if accepted_flash>0:tint=Color("83cbb8")
	if rejected_flash>0 and accepted_flash<=0:tint=Color("e797d9") if game.store.options.colorblind else Color("e99b7e")
	for i in game.players.size():
		var target:Dictionary=game._nearest_target(game.players[i])
		if target.get("kind","")=="delivery" and target.index==queue_index:
			var focus:Color=Color("83c4d0") if i==0 else Color("edc56a")
			draw_rect(Rect2(r.position-position-Vector2.ONE*i*2,r.size+Vector2.ONE*i*4),focus,false,2)
	draw_circle(Vector2(47,-25),3,tint)
	if accepted_flash>0:
		draw_polyline(PackedVector2Array([Vector2(-50,4),Vector2(-46,8),Vector2(-39,-1)]),Color("eef0c6"),2)
	if rejected_flash>0 and accepted_flash<=0:
		game.board.text(self,"!",Vector2(-50,14),12,Color("ffe0b1"))
	for effect in effects:
		var at:=kit_position()
		game.board.image(self,effect.kit,Rect2(at-Vector2(13,13),Vector2(26,26)))

func kit_position() -> Vector2:
	return Vector2(0,15) # O kit aparece no peitoril, sem transporte mecânico.
