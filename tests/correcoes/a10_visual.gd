extends SceneTree
## A10: partida real da Biblioteca sem atendimento; chegadas e caminhada pelo jogo, sem fixture de fila.
var game:Node2D
const OUTPUT="res://docs/correcoes/2026-11-30/capturas/"
func _initialize():call_deferred("run")
func run():
	game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await process_frame
	game.store.path="user://a10_visual.cfg";game.store.backup="user://a10_visual.bak"
	root.get_node("SessaoJogador").cooperative=false
	game.start_phase(0);game.begin_round();game.round_state.rng.seed=10
	var frames:=0
	while frames<60*60:
		await physics_frame;frames+=1
		var waiting:=0
		for id in game.round_state.students:if game.round_state.students[id].waiting:waiting+=1
		if waiting>=int(game.round_state.phase.cap):break
	var sizes:Array=game.round_state.queues.map(func(queue):return queue.size())
	game.board.queue_redraw();game.hud.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUTPUT+"a10_biblioteca_tres_filas.png")
	var ok:bool=sizes.min()>=1
	print(JSON.stringify({"frames":frames,"queues":sizes,"status":"passed" if ok else "failed","engine":Engine.get_version_info().string,"human_approval":"pending"}))
	quit(0 if ok else 1)
