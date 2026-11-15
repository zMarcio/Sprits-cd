extends "res://tests/features/janela_visual.gd"
## Mesmas fixtures/validação, em galeria própria para preservar a versão frontal.
func capture(name:String):
	game.board.queue_redraw();game.hud.queue_redraw()
	for visual in game.table_visuals+game.stock_visuals+game.delivery_visuals:visual.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/features/F05-topdown/capturas/"+name+".png")
