extends Node2D
var game
const Layout=preload("res://scripts/jogo/campus_layout.gd")
const Decor=preload("res://scripts/jogo/campus_decor.gd")
const Wall=preload("res://scripts/jogo/campus_parede.gd")
const CREAM:=Color("f0edd6")
const INK:=Color("153540")
const Screen = preload("res://scripts/ui/tela_festival.gd")
const FestivalHUD = preload("res://scripts/ui/hud_festival.gd")
const Atendimento = preload("res://scripts/ui/atendimento_hud.gd")
const Ambiente = preload("res://scripts/ui/ambiente_fase.gd")
const Avisos = preload("res://scripts/ui/avisos_fase.gd")
var font:Font
func _ready() -> void:font=preload("res://scripts/ui/tipografia_festival.gd").ACTION
func text(canvas:CanvasItem,value:String,at:Vector2,size:int=16,color:Color=CREAM,width:float=-1) -> void:
	canvas.draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,width,roundi(size*float(game.store.options.scale)),color)
func image(canvas:CanvasItem,id:String,rect:Rect2) -> void:
	var texture:Texture2D=game.icon(id)
	if texture!=null:canvas.draw_texture_rect(texture,rect,false)
func _draw_route(points: PackedVector2Array) -> void:
	for i in range(points.size() - 1):
		var start: Vector2 = points[i]
		var direction: Vector2 = (points[i + 1] - start).normalized()
		for step in range(0, int(start.distance_to(points[i + 1])), 12):
			draw_circle(start + direction * step, 3, Color("e39b22"))
	var direction: Vector2 = (points[-1] - points[-2]).normalized()
	var wing: Vector2 = direction.orthogonal() * 7
	draw_colored_polygon(PackedVector2Array([points[-1], points[-1] - direction * 12 + wing, points[-1] - direction * 12 - wing]), Color("e39b22"))
func _draw() -> void:
	if game==null or not is_instance_valid(game.hud):return
	var frame: Rect2 = game.display_area()
	if not game.world.visible or game.round_state == null:
		var campus: Texture2D = game.icon("res://backgrounds/praca_convivencia_1920x1080.png")
		Screen.draw_cover(self, campus, frame)
		draw_rect(frame, Color(0.02, 0.09, 0.10, 0.55))
		return
	var theme:Dictionary=Layout.theme(game.selected_phase)
	var accent:=Color(theme.accent)
	var background: Texture2D = game.icon(game.phases[game.selected_phase].background)
	Screen.draw_cover(self, background, frame)
	draw_rect(frame, Color(0.03, 0.08, 0.08, 0.12))
	if background!=null:draw_texture_rect_region(background,Rect2(frame.position.x,80,frame.size.x,77),Layout.background_panorama(game.selected_phase))
	Ambiente.frontage(self,game.selected_phase)
	Ambiente.queues(self,game.selected_phase)
	# Espaço do jogador, mobiliário e colisões usam uma planta única.
	Decor.box(self,Layout.WORK,Color(theme.floor),8)
	Decor.floor_pattern(self,Rect2(60,332,1032,276),theme,game.selected_phase)
	Ambiente.lighting(self,game.selected_phase)
	for prop in Layout.props(game.selected_phase):Decor.draw_prop(self,prop,theme)
	# Parede revestida e balcão compartilham a arte do passa-pratos visto de cima.
	Wall.draw(self,game.icon(Wall.TEXTURE))
	Decor.draw_doors(self, font)
	for q in 3:
		var target := Vector2(Layout.SPOTS[q].x, 184)
		_draw_route(PackedVector2Array([Vector2(576, 166), Vector2(576, 180), Vector2(target.x, 180), target]))
	_draw_route(PackedVector2Array([Vector2(1060, 170), Vector2(1120, 170), Vector2(1120, 480), Layout.EXIT_OUTER]))
	Avisos.feedback(self,self)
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
			var end := start + direction * (19 + i % 4 * 5)
			draw_polyline(PackedVector2Array([start, start.lerp(end,0.55) + direction.orthogonal() * 2.0, end]),Color(.9,.98,1,.44),1.5,true)
func draw_hud(canvas:CanvasItem) -> void:
	if font==null:return
	var frame: Rect2 = game.display_area()
	canvas.draw_rect(Rect2(frame.position, Vector2(frame.size.x, 80.0 - frame.position.y)), Color("0d2335"))
	if game.round_state==null or not game.world.visible:
		text(canvas,"CAMINHOS DA UNIFOR",Vector2(28,48),24)
		return
	var state=game.round_state
	FestivalHUD.header(self, canvas)
	Avisos.draw(self,canvas)
	if game.screen not in ["playing","pause","options","recipes","confirm"]:
		return
	var targets: Array[Dictionary] = []
	var focus := [[], [], []]
	for i in game.players.size():
		var target: Dictionary = game._nearest_target(game.players[i])
		targets.append(target)
		if target.get("kind") == "delivery":
			focus[target.index].append(i)
	for q in game.delivery_visuals.size():
		Atendimento.draw_counter(self,canvas,q,focus[q])
	for id in game.actors:
		if state.students.has(id):
			Atendimento.draw_student(self,canvas,state.students[id],game.actors[id])
	canvas.draw_rect(Rect2(frame.position.x, 674, frame.size.x, frame.end.y - 674), Color("102c3a"))
	for i in game.players.size():
		_draw_player_panel(canvas,i,targets[i])

func bubble_rect(position:Vector2) -> Rect2:
	return Atendimento.student_rect(position)

func order_rect(q:int) -> Rect2:
	return Atendimento.receipt_rect(q)

func source_context(player_index:int,source:int) -> Array[String]:
	var state=game.round_state
	var label:String=state.catalog.name_of(state.sources[source])
	if state.hands[player_index].is_empty():return ["Pegar: "+label,game.action_hint("interagir",player_index)+": coletar um componente"]
	return ["Estoque: "+label,"Mãos ocupadas · libere para pegar"]
func _draw_player_panel(canvas:CanvasItem,i:int,target:Dictionary) -> void:
	var state=game.round_state
	var x:=16+i*576
	var tint:=Color("83c4d0") if i==0 else Color("edc56a")
	FestivalHUD.player_badge(canvas,i,x,not state.hands[i].is_empty())
	text(canvas,"P%d"%(i+1),Vector2(x+23,702),8,tint)
	if not state.hands[i].is_empty():
		image(canvas,state.hands[i],Rect2(x+44,681,30,30))
	var line1:String=game.action_hint("interagir",i)+": pegar ou entregar"
	var line2:String=game.action_hint("descartar",i)+": descartar · monte na mesa"
	if not target.is_empty():
		if target.kind not in ["source","delivery"]:canvas.draw_arc(target.position,26,0,TAU,32,tint,2)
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
		elif target.kind=="source":
			var context:=source_context(i,target.index)
			line1=context[0];line2=context[1]
		elif target.kind=="delivery":
			var hint := Atendimento.delivery_hint(self,target.index,i)
			line1 = hint[0]
			line2 = hint[1]
	text(canvas,fit_label(line1,11,440),Vector2(x+94,690),11)
	text(canvas,fit_label(line2,11,440),Vector2(x+94,713),11,Color("b9d4cc"))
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
	if state.candidates(proposed).is_empty():
		return ["Incompatível","Item na mão"]
	return ["Toque: colocar","Componente"]
