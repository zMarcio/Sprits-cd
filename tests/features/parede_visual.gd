extends "res://tests/features/janela_visual.gd"
## Fixtures existentes em galeria própria; preserva as imagens das revisões anteriores.
func capture(name:String):
	game.board.queue_redraw();game.hud.queue_redraw()
	for visual in game.table_visuals+game.stock_visuals+game.delivery_visuals:visual.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/features/F05-paredes/capturas/"+name+".png")
