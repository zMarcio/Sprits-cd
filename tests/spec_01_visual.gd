extends SceneTree
## Capturas do render real; executar com um servidor gráfico disponível.
var arena: Node2D
func _initialize() -> void:
	call_deferred("_run")
func capture(filename: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png("res://tests/evidencias/" + filename)
func _run() -> void:
	arena = load("res://scenes/validacao/spec_01.tscn").instantiate()
	root.add_child(arena)
	await capture("spec01_selecao.png")
	arena.mode_picker.select(1)
	arena.appearance_picker.select(1)
	arena._prepare_room()
	await process_frame
	arena.pause_panel.get_child(0).get_child(1).pressed.emit()
	await capture("spec01_cooperativo.png")
	arena._toggle_pause()
	await capture("spec01_pausa.png")
	quit()
