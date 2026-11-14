extends Node2D
var game
const CREAM := Color("f0edd6")
const INK := Color("153540")
var font: Font

func _ready() -> void:
	font = ThemeDB.fallback_font

func text(canvas: CanvasItem, value: String, at: Vector2, size: int = 16, color: Color = CREAM, width: float = -1) -> void:
	var scale_factor: float = game.store.options.scale
	canvas.draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,width,roundi(size*scale_factor),color)

func image(canvas: CanvasItem, id: String, rect: Rect2) -> void:
	var texture: Texture2D = game.icon(id)
	if texture != null:
		canvas.draw_texture_rect(texture,rect,false)

func _draw() -> void:
	if game==null or not is_instance_valid(game.hud):
		return
	var active_world: bool = game.world.visible and game.round_state != null
	var bg: String = game.phases[game.selected_phase].background if active_world else "res://backgrounds/praca_convivencia_1920x1080.png"
	image(self,bg,Rect2(0,80,1152,640))
	draw_rect(Rect2(0,80,1152,640),Color(0.02,0.09,0.10,0.40 if active_world else 0.55))
	if not active_world:
		return
	draw_rect(Rect2(134,292,884,326),Color("153e3d"))
	draw_rect(Rect2(156,308,840,288),Color("dfd7ad"))
	for x in range(160,996,32):
		draw_line(Vector2(x,308),Vector2(x,596),Color(0.5,0.5,0.35,0.10))
	for y in range(308,596,32):
		draw_line(Vector2(156,y),Vector2(996,y),Color(0.5,0.5,0.35,0.10))
	for rect in [Rect2(144,296,864,12),Rect2(144,596,864,12),Rect2(144,296,12,312),Rect2(996,296,12,312)]:
		draw_rect(rect,Color("6d8974"))
	for i in 3:
		var x: float = game.SPOTS[i].x
		draw_rect(Rect2(x-64,286,128,27),Color("237585"))
		text(self,"ENTREGA %d" % (i+1),Vector2(x-53,305),12)
		for j in 5:
			draw_circle(game.queue_position(i,j),9,Color(0.8,0.95,0.85,0.13))
	for i in game.round_state.sources.size():
		var at: Vector2 = game.source_position(i)
		draw_rect(Rect2(at-Vector2(23,15),Vector2(46,35)),Color("448479"))
		image(self,game.round_state.sources[i],Rect2(at-Vector2(18,25),Vector2(36,36)))
	for i in game.round_state.tables.size():
		var at: Vector2 = game.table_position(i)
		image(self,"res://assets/gameplay/montagem/bancada_montagem_0%d.png" % (i+1),Rect2(at-Vector2(64,64),Vector2(128,86)))
		var items: Array = game.round_state.table_items(i)
		for j in items.size():
			image(self,items[j],Rect2(at+Vector2(-40+j*28,-47),Vector2(32,32)))
		text(self,"MESA %d" % (i+1),at+Vector2(-33,40),12,INK)
	if game.wind_elapsed >= 0 and not game.store.options.reduced:
		var direction: Vector2 = game.wind_direction
		for i in 18:
			var t: float = game.round_state.elapsed
			var start := Vector2(fposmod(i*83+t*direction.x*190,840)+156,fposmod(i*47+t*direction.y*190,278)+312)
			draw_line(start,start+direction*28,Color(0.9,0.98,1,0.5),2)

func draw_hud(canvas: CanvasItem) -> void:
	if font==null:
		return
	canvas.draw_rect(Rect2(0,0,1152,80),Color("102c3a"))
	if game.round_state==null or not game.world.visible:
		text(canvas,"CAMINHOS DA UNIFOR",Vector2(28,48),24)
		return
	var state = game.round_state
	text(canvas,"Sem limite" if state.tranquil else "%02d:%02d" % [int(ceil(state.remaining))/60,int(ceil(state.remaining))%60],Vector2(22,36),20)
	text(canvas,"%d / %d pontos%s" % [state.points,state.phase.goal," ✓" if state.passed else ""],Vector2(310,36),20)
	text(canvas,"Combo +%d%%" % mini(state.combo,15),Vector2(770,36),18)
	text(canvas,"%d · %s" % [game.selected_phase+1,state.phase.name],Vector2(22,65),13)
	text(canvas,"Esc / Start: pausa e receitas",Vector2(748,66),12)
	if game.screen not in ["playing","pause","options","recipes","confirm"]:
		return
	for queue in 3:
		_draw_order(canvas,queue)
	for id in game.actors:
		if not state.students.has(id):
			continue
		var student: Dictionary = state.students[id]
		var actor: Node2D = game.actors[id]
		if not student.waiting:
			continue
		var fraction: float = clampf(student.patience / state.phase.patience,0,1)
		var color: Color = Color("4eafd1") if game.store.options.colorblind else Color("58ce8c")
		if fraction < 0.4:
			color = Color("ffd166")
		if fraction < 0.2:
			color = Color("df82c3") if game.store.options.colorblind else Color("f87965")
		canvas.draw_rect(Rect2(actor.position+Vector2(-20,3),Vector2(40,5)),Color("19353c"))
		canvas.draw_rect(Rect2(actor.position+Vector2(-20,3),Vector2(40*fraction,5)),color)
		if fraction <= 0.2:
			text(canvas,"TEMPO!",actor.position+Vector2(-22,21),8,Color("ffd166"))
		if state.heap.peek()==id:
			text(canvas,"▼",actor.position+Vector2(-7,-70),13,Color("ffd166"))
	for i in game.players.size():
		var player: CharacterBody2D = game.players[i]
		canvas.draw_rect(Rect2(player.position+Vector2(16,-34),Vector2(28,28)),Color("153d48"))
		if not state.hands[i].is_empty():
			image(canvas,state.hands[i],Rect2(player.position+Vector2(17,-33),Vector2(26,26)))
		var target: Dictionary = game._nearest_target(player)
		if target.is_empty():
			continue
		canvas.draw_arc(target.position,26,0,TAU,32,Color("225f71") if i==0 else Color("bc7e26"),2)
		if target.kind=="table":
			_draw_table_panel(canvas,i,target.index)
		elif target.kind=="source":
			text(canvas,"P%d: %s" % [i+1,state.catalog.name_of(state.sources[target.index])],Vector2(32,640+i*22),12)
	canvas.draw_rect(Rect2(0,672,1152,48),Color("102c3a"))
	text(canvas,game.feedback.left(110) if game.feedback_time>0 else "Um item por viagem · complete a mesa · entregue ao primeiro da fila · Q / X descarta",Vector2(20,699),13)
	if game.wind_elapsed >= 0:
		var current := direction_name(game.wind_direction)
		var message := "VENTO → " + current
		if game.wind_elapsed>=1 and game.wind_elapsed<3:
			message += " · muda para %s em %.1f s" % [direction_name(game.wind_next),3-game.wind_elapsed]
		text(canvas,message,Vector2(205,369),14,Color("164b67"))
	elif game.wind_due<=2:
		text(canvas,"VENTO EM %.1f s → %s" % [game.wind_due,direction_name(game.wind_direction)],Vector2(205,369),14,Color("164b67"))
	if game.rival_away>0:
		text(canvas,"Veterano afastado: %.0f s" % ceil(game.rival_away),Vector2(672,395),12,INK)
	elif game.rival_target>=0:
		text(canvas,"Veterano chegando! Interaja pelo balcão para afastar.",Vector2(260,395),12,INK)

func direction_name(direction: Vector2) -> String:
	if direction==Vector2.LEFT:return "ESQUERDA"
	if direction==Vector2.RIGHT:return "DIREITA"
	if direction==Vector2.UP:return "CIMA"
	return "BAIXO"

func order_rect(queue: int) -> Rect2:
	return Rect2(game.SPOTS[queue].x-224,94,184,184)

func fit_label(value: String, size: int, width: float) -> String:
	var pixels := roundi(size * float(game.store.options.scale))
	if font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x <= width:
		return value
	var shortened := value
	while not shortened.is_empty() and font.get_string_size(shortened+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x > width:
		shortened = shortened.left(shortened.length()-1)
	return shortened+"…"

func _draw_order(canvas: CanvasItem, queue: int) -> void:
	var rect := order_rect(queue)
	var x := rect.position.x
	canvas.draw_rect(rect,Color("153d48"))
	var state = game.round_state
	text(canvas,"PONTO %d · fila %d/5" % [queue+1,state.queues[queue].size()],Vector2(x+6,114),10)
	if state.queues[queue].is_empty():
		text(canvas,fit_label("Aguardando colegas",10,172),Vector2(x+6,138),10)
		return
	var student: Dictionary = state.students[state.queues[queue][0]]
	var recipe: Dictionary = state.catalog.recipe_for(student.kit)
	text(canvas,fit_label(recipe.name.replace("Preparação ENADE","ENADE"),11,172),Vector2(x+6,138),11)
	image(canvas,student.kit,Rect2(x+6,148,34,34))
	for i in recipe.ingredients.size():
		image(canvas,recipe.ingredients[i],Rect2(x+48+i*32,148,30,30))
	var waiting_text := "a caminho"
	if student.waiting:
		waiting_text = "%.0f s" % ceil(student.patience/state.rate(student))
		if not student.get("ready_for_delivery",false):
			waiting_text += " · avançando"
	text(canvas,fit_label(waiting_text,10,172),Vector2(x+6,202),10)
	if student.anxious:
		text(canvas,fit_label("! Ansioso · 1,25×",10,172),Vector2(x+6,226),10,Color("ffd166"))
	if student.waiting and student.get("ready_for_delivery",false) and state.health_enabled and state.phase.id>=1 and student.patience/state.phase.patience<=state.critical_fraction:
		text(canvas,"+ Acolher",Vector2(x+6,248),10,Color("ffd166"))
		text(canvas,fit_label(game.action_hint("encaminhar"),9,172),Vector2(x+6,268),9,Color("ffd166"))

func _draw_table_panel(canvas: CanvasItem, player_index: int, table: int) -> void:
	var content: Array = game.round_state.table_items(table)
	var at := Vector2(18 if player_index==0 else 1016,338)
	canvas.draw_rect(Rect2(at,Vector2(118,222)),Color("153d48"))
	text(canvas,"P%d / MESA %d" % [player_index+1,table+1],at+Vector2(6,22),10)
	if content.is_empty():
		text(canvas,"Vazia",at+Vector2(6,50),11)
	else:
		var selected: int = posmod(game.selection[player_index],content.size())
		for i in content.size():
			if i==selected:
				canvas.draw_rect(Rect2(at+Vector2(4,32+i*42),Vector2(109,40)),Color("3c737b"))
			image(canvas,content[i],Rect2(at+Vector2(10,35+i*42),Vector2(34,34)))
			text(canvas,"◀" if i==selected else "",at+Vector2(58,59+i*42),12)
	var hints := table_hints(player_index,table)
	text(canvas,fit_label(hints[0],9,109),at+Vector2(4,181),9)
	text(canvas,fit_label(hints[1],9,109),at+Vector2(4,201),9)
	if game.holding.has(player_index):
		var fraction: float = clampf(game.holding[player_index].elapsed/float(game.tuning.table_hold_seconds),0,1)
		canvas.draw_rect(Rect2(at+Vector2(4,210),Vector2(109*fraction,5)),Color("ffd166"))

func table_hints(player_index: int, table: int) -> Array:
	var state = game.round_state
	var held: String = state.hands[player_index]
	if held.is_empty():
		return ["Mesa vazia","Traga componente"] if state.table_items(table).is_empty() else ["Toque: próximo","Segure: retirar"]
	if state.catalog.items[held].kind == "kit":
		return ["Kit nas mãos","Leve ao balcão"]
	if not state.tables[table].result.is_empty():
		return ["Mesa com kit","Libere as mãos"]
	var proposed: Array = state.tables[table].items.duplicate()
	proposed.append(held)
	if state.catalog.candidates(proposed,state.phase.profiles).is_empty():
		return ["Incompatível","Item na mão"]
	return ["Toque: depositar","Componente"]
