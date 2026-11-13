extends Node
## Somente preferências da Spec 1; não implementa save de campanha.
var cooperative := false
var p1_appearance := "menino"
var devices: Array[int] = [-1, -1]
const PREFERENCES := "user://spec01_aparencia.cfg"

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(PREFERENCES) == OK:
		var saved: String = str(config.get_value("jogador", "aparencia", "menino"))
		if saved in ["menino", "menina"]:
			p1_appearance = saved

func appearance_for(player_id: int) -> String:
	if player_id == 1:
		return p1_appearance
	return "menina" if p1_appearance == "menino" else "menino"

func save_appearance() -> Error:
	var config := ConfigFile.new()
	config.set_value("jogador", "aparencia", p1_appearance)
	return config.save(PREFERENCES)
