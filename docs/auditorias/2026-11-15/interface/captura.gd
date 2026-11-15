extends "res://tests/features/janela_visual.gd"
const AUDIT_OUTPUT="res://docs/auditorias/2026-11-15/interface/capturas/"
func save_frame(name:String):
 game.board.queue_redraw();game.hud.queue_redraw()
 for visual in game.table_visuals+game.stock_visuals+game.delivery_visuals:visual.queue_redraw()
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(AUDIT_OUTPUT+name+".png")
func save_bottom(name:String):
 await process_frame;await process_frame
 for scroll in game.menus.find_children("*","ScrollContainer",true,false):scroll.scroll_vertical=100000
 await process_frame;await process_frame
 await save_frame(name)
func capture(name:String):
 await save_frame(name)
 if name=="fila_cinco_150":
  game.show_pause();await save_frame("pausa_150")
  game.show_recipes();await save_frame("receitas_festival_150");await save_bottom("receitas_festival_150_final")
  game.show_options();await save_frame("opcoes_150");await save_bottom("opcoes_150_final")
  game.show_setup();await save_frame("selecao_150");await save_bottom("selecao_150_final")
  game.show_map();await save_frame("mapa_150");await save_bottom("mapa_150_final")
  game.show_album();await save_frame("album_150");await save_bottom("album_150_final")
  game.show_menu();await save_frame("menu_150")
