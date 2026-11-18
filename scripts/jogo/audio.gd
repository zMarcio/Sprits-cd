extends Node
const CHARACTER_AUDIO := "res://audio/personagens/"
const SURFACES := ["calcada", "quadra", "cultural", "praca"]
const CHARACTER_CUES := ["collect", "take", "deposit", "craft", "correct", "health", "discard", "error"]
var footstep_players: Array[AudioStreamPlayer] = []
var step_samples: Array[AudioStream] = []
var step_variant := [0, 1]
var cue_cache: Dictionary = {}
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
	for i in 2:
		var shoe := AudioStreamPlayer.new()
		shoe.bus = "Effects"
		shoe.volume_db = -9
		add_child(shoe)
		footstep_players.append(shoe)
	speech = AudioStreamPlayer.new()
	speech.bus = "Dialogue"
	add_child(speech)

func apply(options: Dictionary) -> void:
	settings = options
	for pair in [["Music","music"],["Effects","effects"],["Dialogue","dialogue"]]:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(pair[0]), linear_to_db(maxf(0.0001, options[pair[1]])))

func prepare_footsteps(phase: int) -> void:
	step_samples.clear()
	step_variant = [0, 1]
	if silent:
		return
	for foot in 2:
		step_samples.append(load(CHARACTER_AUDIO + "passo_%s_%d.wav" % [SURFACES[phase], foot]))

func play_footstep(index: int) -> void:
	if silent or paused_mix or step_samples.is_empty():
		return
	var shoe := footstep_players[index]
	shoe.stream = step_samples[step_variant[index]]
	shoe.pitch_scale = 0.97 if index == 0 else 1.06
	step_variant[index] = 1 - step_variant[index]
	shoe.play()

func play_effect(kind: String) -> void:
	if silent:
		return
	var file := CHARACTER_AUDIO + kind + ".wav" if kind in CHARACTER_CUES else "res://audio/%s.wav" % kind
	if not cue_cache.has(kind):
		if not ResourceLoader.exists(file):
			return
		cue_cache[kind] = load(file)
	for effect in effects:
		if not effect.playing:
			effect.stream = cue_cache[kind]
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
	for shoe in footstep_players:
		shoe.stream_paused = value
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

	for shoe in footstep_players:
		if is_instance_valid(shoe):
			shoe.stop()
			shoe.stream = null
