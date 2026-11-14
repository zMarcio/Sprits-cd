extends SceneTree
var checks:=0
func _initialize():call_deferred("run")
func tap_tab(reverse:bool=false):
	var event:=InputEventKey.new();event.physical_keycode=KEY_TAB;event.keycode=KEY_TAB;event.shift_pressed=reverse;event.pressed=true;Input.parse_input_event(event)
	event=event.duplicate();event.pressed=false;Input.parse_input_event(event)
	for i in 3:await process_frame
func run():
	var game=load("res://scenes/jogo/campanha.tscn").instantiate();root.add_child(game);await process_frame
	for scale in [1.0,1.25,1.5]:
		game.store.options.scale=scale;game.show_options();await process_frame;await process_frame
		var scroll=game.menus.get_child(0).get_child(0)
		assert(scroll.follow_focus)
		for reverse in [false,true]:
			for i in 24:
				await tap_tab(reverse)
				var focus=root.gui_get_focus_owner()
				if focus==null:continue
				var rect:Rect2=focus.get_global_rect();var viewport:Rect2=scroll.get_global_rect()
				assert(rect.position.y>=viewport.position.y-2 and rect.end.y<=viewport.end.y+2,"focus outside "+str(scale)+str(rect)+str(viewport))
				checks+=1
	print("PASS A03: ",checks," focused controls visible at 100/125/150%, forwards/backwards")
	quit()
