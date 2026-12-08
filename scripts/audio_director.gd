extends Node
class_name CityAudioDirector

## One shared, mobile-friendly pool for original synthesized one-shot SFX.
const POOL_SIZE := 8
const SAMPLE_RATE := 22050
var players: Array[AudioStreamPlayer3D] = []
var clips: Dictionary = {}
var next_player := 0

func _ready() -> void:
	add_to_group("city_audio_director")
	for index in range(POOL_SIZE):
		var player := AudioStreamPlayer3D.new()
		player.name = "SFXVoice%d" % index
		player.max_distance = 48.0
		player.unit_size = 7.0
		player.volume_db = -5.0
		add_child(player)
		players.append(player)
	clips["gunshot"] = _make_clip(0.19, 115.0, 0.10, 0.0, 0.72, true)
	clips["punch"] = _make_clip(0.12, 72.0, 0.08, 0.0, 0.35, true)
	clips["footstep"] = _make_clip(0.075, 58.0, 0.05, 0.0, 0.20, true)
	clips["reload"] = _make_clip(0.16, 620.0, 0.035, 0.0, 0.25, false)
	clips["horn"] = _make_clip(0.42, 220.0, 0.07, 0.0, 0.42, false)
	clips["impact"] = _make_clip(0.24, 48.0, 0.10, 0.0, 0.55, true)
	clips["siren"] = _make_siren_clip()

func play_event(event_name: String, world_position: Vector3, volume_db: float = 0.0) -> void:
	if not clips.has(event_name) or players.is_empty():
		return
	var player := players[next_player]
	next_player = (next_player + 1) % players.size()
	player.stop()
	player.stream = clips[event_name] as AudioStream
	player.global_position = world_position
	player.volume_db = -5.0 + clampf(volume_db, -18.0, 6.0)
	player.play()

func _make_clip(duration: float, frequency: float, amplitude: float, _unused: float, tail: float, noise: bool) -> AudioStreamWAV:
	var frames := maxi(1, int(SAMPLE_RATE * duration))
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(frequency * 100.0) + frames
	for index in range(frames):
		var progress := float(index) / float(frames)
		var envelope := pow(1.0 - progress, 2.2)
		var tone := sin(TAU * frequency * float(index) / SAMPLE_RATE)
		var transient := rng.randf_range(-1.0, 1.0) if noise else tone
		var sample := clampf((tone * 0.28 + transient * tail) * amplitude * envelope, -1.0, 1.0)
		var value := int(sample * 32767.0)
		bytes.encode_s16(index * 2, value)
	var stream := AudioStreamWAV.new()
	stream.data = bytes
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	return stream

func _make_siren_clip() -> AudioStreamWAV:
	var frames := int(SAMPLE_RATE * 0.9)
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for index in range(frames):
		var phase := float(index) / float(frames)
		var sweep := 560.0 + 420.0 * sin(phase * TAU * 1.4)
		var envelope := minf(1.0, phase * 12.0) * minf(1.0, (1.0 - phase) * 12.0)
		var sample := sin(TAU * sweep * float(index) / SAMPLE_RATE) * 0.22 * envelope
		bytes.encode_s16(index * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.data = bytes
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	return stream
