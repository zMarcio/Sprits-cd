extends Node2D
## Bancada de estoque: móvel original e itens separados, lendo o conteúdo atual.
var game
var stock_index:=0
func _draw() -> void:
	if game==null or game.round_state==null:return
	game.board.image(self,"res://assets/gameplay/mobiliario/fonte_materiais.png",Rect2(-60,-38,120,80))
	var state=game.round_state
	for source in state.source_groups[stock_index]:
		var at:Vector2=game.source_position(source)-position
		game.board.image(self,state.sources[source],Rect2(at+Vector2(-16,-37),Vector2(32,32)))
	game.board.text(self,"ESTOQUE",Vector2(-27,25),8,Color("f5ead2"))
