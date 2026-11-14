extends Node2D
## Móvel ordenado pelo ponto de profundidade, no mesmo mundo dos personagens.
var game
var table_index := 0
func _draw() -> void:
	if game == null or game.round_state == null:
		return
	game.board.image(self,"res://assets/gameplay/montagem/bancada_montagem_0%d.png" % (table_index+1),Rect2(-64,-64,128,86))
	var items: Array = game.round_state.table_items(table_index)
	for i in items.size():
		game.board.image(self,items[i],Rect2(Vector2(-40+i*28,-47),Vector2(32,32)))
