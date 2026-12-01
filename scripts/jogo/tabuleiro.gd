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
const EXIT_ROUTE := Color("9fd8ea")
func _ready() -> void:font=preload("res://scripts/ui/tipografia_festival.gd").ACTION
func text(canvas:CanvasItem,value:String,at:Vector2,size:int=16,color:Color=CREAM,width:float=-1) -> void:
	canvas.draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,width,roundi(size*float(game.store.options.scale)),color)
func image(canvas:CanvasItem,id:String,rect:Rect2) -> void:
	var texture:Texture2D=game.icon(id)
	if texture!=null:canvas.draw_texture_rect(texture,rect,false)
func _draw_route(points: PackedVector2Array, color: Color = Color("f6c453")) -> void:
	for i in range(points.size() - 1):
		var start: Vector2 = points[i]
		var direction: Vector2 = (points[i + 1] - start).normalized()
		for step in range(0, int(start.distance_to(points[i + 1])), 16):
			var pt := start + direction * step
			draw_circle(pt, 3.4, Color(0.05, 0.12, 0.18, 0.48))
			draw_circle(pt, 2.3, Color(color, 0.85))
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
	draw_rect(frame, Color(0.03, 0.07, 0.11, 0.18))
	Ambiente.frontage(self,game.selected_phase)
	Ambiente.queues(self,game.selected_phase)

	# Sombra externa projetada pela arena e pelo balcão sobre o cenário de fundo.
	var arena_bounds := Rect2(44, 292, 1064, 332)
	Decor.box(self, arena_bounds.grow(14), Color(0.02, 0.05, 0.08, 0.22), 18)
	Decor.box(self, arena_bounds.grow(6), Color(0.03, 0.07, 0.11, 0.36), 14)
	Decor.box(self, Layout.WORK.grow(3), Color(theme.wall).darkened(0.35), 10)

	# Espaço do jogador, mobiliário e colisões usam uma planta única.
	Decor.box(self,Layout.WORK,Color(theme.floor),8)
	Decor.floor_pattern(self,Rect2(60,332,1032,276),theme,game.selected_phase)
	Ambiente.lighting(self,game.selected_phase)
	for prop in Layout.props(game.selected_phase):Decor.draw_prop(self,prop,theme)
	# Parede revestida e balcão compartilham a arte do passa-pratos visto de cima.
	Wall.draw(self,game.icon(Wall.TEXTURE))
	# Mesma geometria que os alunos percorrem (Layout.entry_path/exit_path), DEC-92:
	# entrada em dourado na faixa de baixo, saída em azul-claro na faixa de cima até a porta à direita.
	for q in 3:
		var down := Layout.lane_x(q) - Layout.LANE_OFFSET
		var up := Layout.lane_x(q) + Layout.LANE_OFFSET
		_draw_route(PackedVector2Array([Vector2(Layout.DOOR_IN_X, 166), Vector2(Layout.DOOR_IN_X, Layout.ENTRY_LANE_Y), Vector2(down, Layout.ENTRY_LANE_Y), Vector2(down, Layout.BAY_LANE_Y - 8)]))
		_draw_route(PackedVector2Array([Vector2(up, Layout.BAY_LANE_Y - 8), Vector2(up, Layout.EXIT_LANE_Y)]), EXIT_ROUTE)
	_draw_route(PackedVector2Array([Vector2(Layout.lane_x(0) + Layout.LANE_OFFSET, Layout.EXIT_LANE_Y), Layout.EXIT_DOOR]), EXIT_ROUTE)
	Decor.draw_doors(self, font, game.selected_phase)
	Avisos.feedback(self,self)
	for i in game.round_state.tables.size():
		var tpos: Vector2 = game.table_position(i)
		Decor.box(self, Rect2(tpos + Vector2(-30, -45), Vector2(60, 16)), Color("132d3e", 0.85), 6, accent.darkened(0.2))
		text(self,"MESA %d"%(i+1),tpos+Vector2(-21,-33),10,CREAM)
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
	canvas.draw_rect(Rect2(frame.position.x, 670, frame.size.x, frame.end.y - 670), Color("0d2335"))
	canvas.draw_line(Vector2(frame.position.x, 670), Vector2(frame.end.x, 670), Color("3c6478"), 2)
	for i in game.players.size():
		_draw_player_panel(canvas,i,targets[i])
	if game.players.size() == 1:
		_draw_recipe_strip(canvas)

func _draw_recipe_strip(canvas: CanvasItem) -> void:
	var state = game.round_state
	var recipes: Array = state.available_recipes
	var x := 592.0
	FestivalHUD.ticket(canvas, Rect2(x, 674, 544, 43), Color("142b46"), Color("5a8799"))
	text(canvas, "RECEITAS:", Vector2(x + 12, 700), 10, Color("ffd36a"))
	var count := mini(recipes.size(), 4)
	var step := 112.0 if count <= 3 else 108.0
	for r_idx in count:
		var rec: Dictionary = recipes[r_idx]
		var rx := x + 78.0 + r_idx * step
		Decor.box(canvas, Rect2(rx, 679, 28, 32), Color("fff4d6"), 4, Color("ffd36a"))
		image(canvas, rec.id, Rect2(rx + 2, 681, 24, 24))
		var ing: Array = rec.get("ingredients", [])
		for k in ing.size():
			var ix := rx + 31.0 + k * 21.0
			Decor.box(canvas, Rect2(ix, 685, 19, 20), Color("24445c"), 3, Color("689aad"))
			image(canvas, ing[k], Rect2(ix + 1, 686, 17, 17))
	if recipes.size() > 4:
		text(canvas, "+%d (Esc)" % (recipes.size() - 4), Vector2(x + 488, 700), 9, Color("b9d4cc"))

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
