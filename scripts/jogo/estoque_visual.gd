extends Node2D
## Tampo visto de cima, lugares e componentes independentes do fundo/arte base.
const Layout=preload("res://scripts/jogo/campus_layout.gd")
const Decor=preload("res://scripts/jogo/campus_decor.gd")
var game
var stock_index:=0
func _draw() -> void:
	if game==null or game.round_state==null:return
	game.board.image(self,"res://assets/gameplay/mobiliario/topdown/bancada_base.tres",Rect2(-64,-32,128,64))
	var state=game.round_state
	var focuses:Dictionary=game.source_focuses()
	for source in state.source_groups[stock_index]:
		var global:Rect2=Layout.source_slot_rect(source,state.source_groups)
		var slot:=Rect2(global.position-position,global.size)
		Decor.box(self,slot,Color("eee4c5"),4,Color("ae966c"))
		var at:Vector2=game.source_position(source)-position
		game.board.image(self,state.sources[source],Rect2(at-Vector2(16,16),Vector2(32,32)))
		for player in focuses:
			if focuses[player]!=source:continue
			var tint:=Color("83c4d0") if player==0 else Color("edc56a")
			var focus:=slot.grow(1)
			draw_rect(focus,tint,false,2 if player==0 else 1)
			if player==1:
				var corners:Array[Vector2]=[focus.position,Vector2(focus.end.x,focus.position.y),focus.end,Vector2(focus.position.x,focus.end.y)]
				for corner in 4:
					var sign_x:=1 if corner in [0,3] else -1
					var sign_y:=1 if corner in [0,1] else -1
					draw_polyline(PackedVector2Array([corners[corner]+Vector2(sign_x*7,0),corners[corner],corners[corner]+Vector2(0,sign_y*7)]),tint,3)
