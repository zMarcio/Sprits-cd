extends Node2D
## Superfície superior coincide com o retângulo de colisão da planta.
const Decor=preload("res://scripts/jogo/campus_decor.gd")
var game
var table_index:=0
func _draw() -> void:
	if game==null or game.round_state==null:return
	Decor.box(self,Rect2(-57,-22,120,52),Color(0,0,0,.17),9)
	Decor.box(self,Rect2(-60,-26,120,52),Color("886547"),9,Color("73583f"))
	Decor.box(self,Rect2(-55,-21,110,42),Color("ead3a0"),7)
	draw_rect(Rect2(-48,-16,96,32),Color("cfb482"),false,1)
	var items:Array=game.round_state.table_items(table_index)
	var start:float=-items.size()*16
	for i in items.size():game.board.image(self,items[i],Rect2(start+i*32,-16,32,32))
