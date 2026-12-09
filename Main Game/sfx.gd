extends Node

const SFX_DIR := "res://audio/sfx/"
const POOL_SIZE := 16   # max sounds playing at once

var _cache := {}
var _players: Array[AudioStreamPlayer] = []

func _ready() -> void:
	var bus := "SFX" if AudioServer.get_bus_index("SFX") != -1 else "Master"
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = bus
		add_child(player)
		_players.append(player)

# pitch_variation of 0.1 means +/-10% random pitch, which stops repeated sounds
# (like zombies chewing) from sounding robotic
func play(sound_name: String, pitch_variation := 0.0, volume_db := 0.0) -> void:
	var stream := _get_stream(sound_name)
	if stream == null:
		return
	for player in _players:
		if not player.playing:
			player.stream = stream
			player.volume_db = volume_db
			player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
			player.play()
			return
	# Every player is busy: the sound is dropped, which is fine during chaotic moments

func _get_stream(sound_name: String) -> AudioStream:
	if _cache.has(sound_name):
		return _cache[sound_name]
	for ext in ["wav", "ogg", "mp3"]:
		var path := "%s%s.%s" % [SFX_DIR, sound_name, ext]
		if ResourceLoader.exists(path):
			_cache[sound_name] = load(path)
			return _cache[sound_name]
	push_warning("SFX: couldn't find sound '%s'" % sound_name)
	_cache[sound_name] = null
	return null
