extends SceneTree
const Round=preload("res://scripts/jogo/rodada.gd")
func _initialize():call_deferred("run")
func run():
	var phases=JSON.parse_string(FileAccess.get_file_as_string("res://data/fases.json"))
	var state=Round.new();state.setup(phases[0],false,true,57);state.start()
	var first:int=state.spawn(0,"medicina","kit_medicina")
	var second:int=state.spawn(0,"medicina","kit_medicina")
	state.arrive(first);state.arrive(second)
	state.hands.assign(["kit_medicina","kit_medicina"])
	assert(state.deliver(0,0))
	var points:int=state.points
	assert(not state.deliver(1,0))
	assert(state.served==1 and state.hands[1]=="kit_medicina" and state.points==points)
	var patience:float=state.students[second].patience
	state.tick(.5)
	assert(state.students[second].patience<patience)
	state.arrive(second)
	assert(state.students[second].patience<patience)
	assert(state.deliver(1,0) and state.served==2)
	print("PASS A06: 7 assertions; successor waits for front, keeps patience and held kit")
	quit()
