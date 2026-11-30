extends SceneTree
var game: Node2D
func _initialize() -> void:call_deferred("run_test")
func run_test() -> void:
	game=load("res://scenes/jogo/campanha.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.store.path="user://performance_test.cfg";game.store.backup="user://performance_test.backup.cfg"
	for i in 3:game.store.progress.normal[str(i)]={"passed":true,"best":0}
	game.start_phase(3);game.begin_round()
	for i in 5:
		var id:int=game.round_state.spawn(i%3)
		var student:Dictionary=game.round_state.students[id]
		var actor=game._new_actor()
		actor.configure(id,student.profile,student.anxious)
		actor.position=game.SPAWNS[i%game.SPAWNS.size()]
		game.actors[id]=actor
	game.round_state.remaining=900
	game.wind_due=0
	game.rival_due=0
	var samples: Array[float]=[]
	var peak_students:=0
	var peak_actors:=0
	var begin:=Time.get_ticks_msec()
	for i in 900:
		await process_frame
		if i>120:
			samples.append(game.get_process_delta_time()*1000)
		peak_students=maxi(peak_students,game.round_state.students.size())
		peak_actors=maxi(peak_actors,game.actors.size()+game.exiting.size())
	samples.sort()
	var total:=0.0
	for sample in samples:total+=sample
	var scope := "Teste headless; não mede renderização ou GPU" if RenderingServer.get_video_adapter_name().is_empty() else "Renderização local; não valida hardware mínimo ou gamepad físico"
	var report={"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_video_adapter_name(),"resolution":"1152x720","frames":samples.size(),"mean_ms":total/maxi(1,samples.size()),"p95_ms":samples[int(samples.size()*.95)],"peak_students":peak_students,"peak_actors":peak_actors,"astar_searches":game.navigation.searches,"astar_cache_hits":game.navigation.cache_hits,"seconds_wall":(Time.get_ticks_msec()-begin)/1000.0,"godot_static_memory_mib":OS.get_static_memory_usage()/1048576.0,"scope":scope}
	var file:=FileAccess.open("res://tests/integracao/desempenho_resultado.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t"));file.close()
	print(JSON.stringify(report))
	game.sound._exit_tree()
	await create_timer(.15).timeout
	quit()
