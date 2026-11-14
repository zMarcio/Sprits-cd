extends SceneTree
func _initialize():call_deferred("run")
func run():
	var game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await process_frame
	game.store.progress.normal={"0":{"passed":true,"best":500},"1":{"passed":true,"best":700},"2":{"passed":true,"best":900}}
	game.start_phase(3);await process_frame
	var profiles=game.StudentVisual.PROFILES
	var checks:=0
	for profile in profiles:
		if profile=="rival":continue
		var frames:SpriteFrames=load("res://personagens/%s/animacoes.tres"%profiles[profile])
		for animation in ["idle_down","idle_up","walk_down","walk_up"]:
			for frame in frames.get_frame_count(animation):
				var texture:Texture2D=frames.get_frame_texture(animation,frame)
				for q in 3:
					for slot in 5:
						var rect:=Rect2(game.queue_position(q,slot)+(Vector2(0,-230)-texture.get_size()/2)*0.12,texture.get_size()*0.12)
						for card in 3:
							assert(not rect.intersects(game.board.order_rect(card)),profile+animation+str(slot)+str(rect))
						checks+=1
	print("PASS A05: ",checks," sprite frames/queue slots unobscured by all order cards")
	quit()
