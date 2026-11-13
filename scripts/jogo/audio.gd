extends Node
var music: AudioStreamPlayer
var effects: Array[AudioStreamPlayer] = []
var speech: AudioStreamPlayer
var settings: Dictionary
var intensity := 0.0
var paused_mix := false
var silent := DisplayServer.get_name() == "headless"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for name in ["Music", "Effects", "Dialogue"]:
		if AudioServer.get_bus_index(name) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, name)
	music = AudioStreamPlayer.new()
	music.bus = "Music"
	music.stream = load("res://audio/campus.wav")
	add_child(music)
	music.finished.connect(func(): music.play())
	if not silent:
		music.play()
	for i in 6:
		var effect := AudioStreamPlayer.new()
		effect.bus = "Effects"
		add_child(effect)
		effects.append(effect)
	speech = AudioStreamPlayer.new()
	speech.bus = "Dialogue"
	add_child(speech)

func apply(options: Dictionary) -> void:
	settings = options
	for pair in [["Music","music"],["Effects","effects"],["Dialogue","dialogue"]]:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(pair[0]), linear_to_db(maxf(0.0001, options[pair[1]])))

func play_effect(kind: String) -> void:
	if silent:
		return
	var file := "res://audio/%s.wav" % kind
	if not ResourceLoader.exists(file):
		return
	for effect in effects:
		if not effect.playing:
			effect.stream = load(file)
			effect.play()
			return

func say(id: String) -> void:
	if silent:
		return
	var file := "res://audio/fala_%s.wav" % id
	if ResourceLoader.exists(file):
		speech.stream = load(file)
		speech.play()
func stop_speech() -> void:
	speech.stop()
func pause_audio(value: bool) -> void:
	paused_mix = value
	for effect in effects:
		effect.stream_paused = value
	speech.stream_paused = value
func _process(delta: float) -> void:
	if is_instance_valid(music):
		var target := -15.0 if paused_mix else lerpf(-8, 0, intensity)
		music.volume_db = lerpf(music.volume_db, target, minf(1, delta * 4))

func _exit_tree() -> void:
	if is_instance_valid(music):
		music.stop()
		music.stream = null
	if is_instance_valid(speech):
		speech.stop()
		speech.stream = null
	for effect in effects:
		if is_instance_valid(effect):
			effect.stop()
			effect.stream = null
