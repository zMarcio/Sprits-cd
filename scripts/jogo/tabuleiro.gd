extends Node2D
var game
const Layout=preload("res://scripts/jogo/campus_layout.gd")
const Decor=preload("res://scripts/jogo/campus_decor.gd")
const CREAM:=Color("f0edd6")
const INK:=Color("153540")
var font:Font
func _ready() -> void:font=ThemeDB.fallback_font
func text(canvas:CanvasItem,value:String,at:Vector2,size:int=16,color:Color=CREAM,width:float=-1) -> void:
	canvas.draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,width,roundi(size*float(game.store.options.scale)),color)
func image(canvas:CanvasItem,id:String,rect:Rect2) -> void:
	var texture:Texture2D=game.icon(id)
	if texture!=null:canvas.draw_texture_rect(texture,rect,false)
func _draw() -> void:
	if game==null or not is_instance_valid(game.hud):return
	if not game.world.visible or game.round_state==null:
		image(self,"res://backgrounds/praca_convivencia_1920x1080.png",Rect2(0,80,1152,640))
		draw_rect(Rect2(0,80,1152,640),Color(0.02,.09,.1,.55))
		return
	var theme:Dictionary=Layout.theme(game.selected_phase)
	var accent:=Color(theme.accent)
	draw_rect(Rect2(0,80,1152,640),Color("75977b"))
	# Praça de circulação dos colegas; nenhuma fachada frontal sobre o mapa.
	Decor.box(self,Rect2(32,100,1088,216),Color("bfb69c"),16)
	for x in range(44,1110,28):
		for y in range(112,309,28):draw_rect(Rect2(x,y,25,25),Color(1,1,.9,.09 if (x+y)%3 else .16))
	for q in 3:
		var x:float=Layout.SPOTS[q].x
		Decor.box(self,Rect2(x-30,158,284,140),Color("e1d6b6"),16)
		for j in 5:
			var slot:Vector2=game.queue_position(q,j)
			draw_arc(slot+Vector2(0,1),22,0,TAU,32,Color("c3b593"),1)
			if j>0:draw_line(slot+Vector2(-28,4),slot+Vector2(-24,4),Color("a89e82"),2)
		Decor.box(self,Rect2(x-38,300,304,34),Color(theme.wall),7)
		draw_line(Vector2(x-32,302),Vector2(x+260,302),accent,3)
	# Espaço do jogador, mobiliário e colisões usam uma planta única.
	Decor.box(self,Layout.WORK,Color(theme.floor),8)
	for x in range(60,1093,32):
		for y in range(334,608,32):
			draw_rect(Rect2(x,y,30,30),Color(theme.tile),false,1)
	for prop in Layout.props(game.selected_phase):Decor.draw_prop(self,prop,theme)
	for wall in Layout.walls():
		draw_rect(wall,Color(theme.wall))
		draw_line(wall.position,Vector2(wall.end.x,wall.position.y),accent,2)
	for q in 3:
		var at:Vector2=Layout.SPOTS[q]
		Decor.box(self,Rect2(at-Vector2(26,10),Vector2(52,26)),accent,7)
		text(self,"0%d"%(q+1),at+Vector2(-12,10),12,INK)
	for i in game.round_state.sources.size():
		var at:Vector2=game.source_position(i)
		Decor.box(self,Rect2(at-Vector2(22,16),Vector2(48,40)),Color(0,0,0,.16),6)
		Decor.box(self,Rect2(at-Vector2(24,20),Vector2(48,40)),Color(theme.wall),6)
		Decor.box(self,Rect2(at-Vector2(21,17),Vector2(42,34)),Color(theme.light),4)
		image(self,game.round_state.sources[i],Rect2(at-Vector2(17,17),Vector2(34,34)))
	for i in game.round_state.tables.size():
		text(self,"MESA %d"%(i+1),game.table_position(i)+Vector2(-31,-34),10,INK)
	if game.selected_phase==3:
		for j in 25:
			var x:=66+j*42
			var y:=376+sin(j*.4)*5
			draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+16,y),Vector2(x+8,y+17)]),accent if j%2 else Color("78a5b4"))
		for j in 24:draw_line(Vector2(66+j*42,376+sin(j*.4)*5),Vector2(108+j*42,376+sin((j+1)*.4)*5),Color(theme.wall),1)
	# Vento permanece uma força real sobre o jogador, com equivalente visual.
	if game.wind_elapsed>=0 and not game.store.options.reduced:
		var direction:Vector2=game.wind_direction
		for i in 18:
			var t:float=game.round_state.elapsed
			var start:=Vector2(fposmod(i*83+t*direction.x*190,1020)+66,fposmod(i*47+t*direction.y*190,250)+348)
			draw_line(start,start+direction*28,Color(.9,.98,1,.6),2)
func draw_hud(canvas:CanvasItem) -> void:
	if font==null:return
	canvas.draw_rect(Rect2(0,0,1152,80),Color("102c3a"))
	if game.round_state==null or not game.world.visible:
		text(canvas,"CAMINHOS DA UNIFOR",Vector2(28,48),24)
		return
	var state=game.round_state
	text(canvas,fit_label("%d · %s"%[game.selected_phase+1,state.phase.name],16,440),Vector2(24,32),16)
	text(canvas,"SEM LIMITE" if state.tranquil else "%02d:%02d"%[int(ceil(state.remaining))/60,int(ceil(state.remaining))%60],Vector2(486,33),19)
	text(canvas,"%d / %d pts%s"%[state.points,state.phase.goal," ✓" if state.passed else ""],Vector2(712,32),16)
	text(canvas,"Combo +%d%%"%mini(state.combo,15),Vector2(966,32),12)
	var notice:="Monte os kits · entregue na ordem da fila"
	if game.wind_elapsed>=0:
		notice="VENTO → "+direction_name(game.wind_direction)
		if game.wind_elapsed>=1 and game.wind_elapsed<3:notice+=" · muda para %s em %.1f s"%[direction_name(game.wind_next),3-game.wind_elapsed]
	elif game.wind_due<=2:notice="VENTO EM %.1f s → %s"%[game.wind_due,direction_name(game.wind_direction)]
	elif game.rival_away>0:notice="Veterano afastado: %.0f s"%ceil(game.rival_away)
	elif game.rival_target>=0:notice="Veterano chegando! Interaja perto dele pelo balcão."
	text(canvas,fit_label(notice,11,790),Vector2(24,63),11,Color("b9d4cc"))
	text(canvas,"Esc / Start: pausa",Vector2(934,63),10,Color("b9d4cc"))
	if game.screen not in ["playing","pause","options","recipes","confirm"]:return
	for q in 3:_draw_order(canvas,q)
	for id in game.actors:
		if state.students.has(id):_draw_student(canvas,state.students[id],game.actors[id])
	canvas.draw_rect(Rect2(0,674,1152,46),Color("102c3a"))
	for i in game.players.size():_draw_player_panel(canvas,i)
	if game.feedback_time>0:
		Decor.box(canvas,Rect2(332,88,488,30),Color("173c47"),10)
		text(canvas,fit_label(game.feedback,10,464),Vector2(344,109),10)
func bubble_rect(position:Vector2) -> Rect2:
	return Rect2(position+Vector2(-26,-118),Vector2(52,54))
func _draw_student(canvas:CanvasItem,student:Dictionary,actor:Node2D) -> void:
	var state=game.round_state
	var r:=bubble_rect(actor.position)
	if r.position.y<116 or r.position.x<4 or r.end.x>1148:return
	var fraction:float=clampf(student.patience/state.phase.patience,0,1)
	var color:=Color("76bd9b") if not game.store.options.colorblind else Color("65b9e4")
	if fraction<.4:color=Color("edc56a")
	if fraction<=.2:color=Color("de8676") if not game.store.options.colorblind else Color("e797d9")
	var head:bool=not state.queues[student.queue].is_empty() and state.queues[student.queue][0]==student.id
	if head:
		canvas.draw_arc(actor.position+Vector2(0,3),25,0,TAU,36,Color("edc56a"),3)
		Decor.box(canvas,Rect2(actor.position+Vector2(-31,13),Vector2(24,18)),Color("edc56a"),5)
		text(canvas,"1º",actor.position+Vector2(-29,27),8,INK)
	Decor.box(canvas,r,Color("fcf0d4"),8,Color("bd8e47") if head else Color("a49a83"))
	canvas.draw_colored_polygon(PackedVector2Array([r.position+Vector2(21,53),r.position+Vector2(31,53),r.position+Vector2(26,59)]),Color("fcf0d4"))
	image(canvas,student.kit,Rect2(r.position+Vector2(10,3),Vector2(32,32)))
	if student.waiting:
		canvas.draw_rect(Rect2(r.position+Vector2(6,36),Vector2(40,4)),Color("ddd3b6"))
		canvas.draw_rect(Rect2(r.position+Vector2(6,36),Vector2(40*fraction,4)),color)
		text(canvas,"%ds"%ceili(student.patience/state.rate(student)),r.position+Vector2(7,51),8,INK)
	else:text(canvas,"…",r.position+Vector2(18,49),10,INK)
	if student.anxious:
		canvas.draw_circle(r.position+Vector2(44,4),8,Color("edc56a"))
		text(canvas,"!",r.position+Vector2(41,9),9,INK)
	if student.waiting and fraction<=.2:
		canvas.draw_rect(r.grow(1),color,false,2)
		text(canvas,"!",r.position+Vector2(36,51),8,INK)
func order_rect(q:int) -> Rect2:
	return Rect2(Layout.SPOTS[q].x+40,302,224,34)
func _draw_order(canvas:CanvasItem,q:int) -> void:
	var state=game.round_state
	var x:float=Layout.SPOTS[q].x
	var title:="PONTO %d · %d/5"%[q+1,state.queues[q].size()]
	text(canvas,title,Vector2(x-28,143),11,INK)
	var r:=order_rect(q)
	if state.queues[q].is_empty():
		text(canvas,"Aguardando colegas",r.position+Vector2(3,22),10)
		return
	var student:Dictionary=state.students[state.queues[q][0]]
	var recipe:Dictionary=state.catalog.recipe_for(student.kit)
	var ready:bool=student.get("ready_for_delivery",false)
	var status:="ENTREGAR" if ready else "A CAMINHO"
	if ready and state.health_enabled and state.phase.id>=1 and student.patience/state.phase.patience<=state.critical_fraction:
		status="ACOLHER"
	text(canvas,fit_label(status,9,124),r.position+Vector2(2,22),9,Color("edc56a"))
	for i in recipe.ingredients.size():image(canvas,recipe.ingredients[i],Rect2(r.position+Vector2(128+i*29,2),Vector2(28,28)))
func _draw_player_panel(canvas:CanvasItem,i:int) -> void:
	var state=game.round_state
	var player:CharacterBody2D=game.players[i]
	var x:=16+i*576
	var target:Dictionary=game._nearest_target(player)
	var tint:=Color("83c4d0") if i==0 else Color("edc56a")
	text(canvas,"P%d"%(i+1),Vector2(x,696),12,tint)
	Decor.box(canvas,Rect2(x+40,679,34,34),Color("31515a"),7)
	if not state.hands[i].is_empty():
		image(canvas,state.hands[i],Rect2(x+42,681,30,30))
		image(canvas,state.hands[i],Rect2(player.position+Vector2(18,-12),Vector2(25,25)))
	var line1:String=game.action_hint("interagir",i)+": pegar ou entregar"
	var line2:String=game.action_hint("descartar",i)+": descartar · monte na mesa"
	if not target.is_empty():
		canvas.draw_arc(target.position,26,0,TAU,32,tint,2)
		if target.kind=="table":
			var items:Array=state.table_items(target.index)
			line1="MESA %d"%(target.index+1)
			for j in items.size():
				var at:=Vector2(x+180+j*28,675)
				if posmod(game.selection[i],maxi(1,items.size()))==j:Decor.box(canvas,Rect2(at,Vector2(24,24)),Color("527e7b"),4,tint)
				image(canvas,items[j],Rect2(at+Vector2(1,1),Vector2(22,22)))
			var hints:=table_hints(i,target.index)
			line2=hints[0]+" · "+hints[1]
			if game.holding.has(i):canvas.draw_rect(Rect2(x+94,714,440*clampf(game.holding[i].elapsed/float(game.tuning.table_hold_seconds),0,1),3),tint)
		elif target.kind=="source":line1="Pegar: "+state.catalog.name_of(state.sources[target.index])
		elif target.kind=="delivery":
			line1="Entregar ao 1º · ponto %d"%(target.index+1)
			line2=game.action_hint("encaminhar",i)+": acolher quando indicado"
	text(canvas,fit_label(line1,10,440),Vector2(x+94,690),10)
	text(canvas,fit_label(line2,10,440),Vector2(x+94,713),10,Color("b9d4cc"))
func direction_name(direction:Vector2) -> String:
	if direction==Vector2.LEFT:return "ESQUERDA"
	if direction==Vector2.RIGHT:return "DIREITA"
	if direction==Vector2.UP:return "CIMA"
	return "BAIXO"
func fit_label(value:String,size:int,width:float) -> String:
	var pixels:=roundi(size*float(game.store.options.scale))
	if font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x<=width:return value
	var shortened:=value
	while not shortened.is_empty() and font.get_string_size(shortened+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>width:shortened=shortened.left(shortened.length()-1)
	return shortened+"…"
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
	return ["Toque: colocar","Componente"]
