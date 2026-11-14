extends SceneTree
func _initialize():call_deferred("run")
func run():
	var game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await process_frame
	game.start_phase(0);game.begin_round();var state=game.round_state
	assert(game.board.table_hints(0,0)[0]=="Mesa vazia")
	state.collect(0,state.sources.find("bolsa_reutilizavel"))
	assert(game.board.table_hints(0,0)[0]=="Toque: depositar")
	assert(state.deposit(0,0))
	assert(game.board.table_hints(0,0)[1]=="Segure: retirar")
	state.collect(0,state.sources.find("vade_mecum"))
	assert(game.board.table_hints(0,0)[0]=="Incompatível")
	assert(not state.deposit(0,0) and state.hands[0]=="vade_mecum")
	state.hands[0]="kit_medicina"
	assert(game.board.table_hints(0,0)[1]=="Leve ao balcão")
	print("PASS A07: 7 assertions; table hints match available deposit/select/withdraw actions")
	quit()
