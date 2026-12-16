extends Node

const MUSIC_DIR := "res://audio/music/"
const SILENT_DB := -40.0

var _player: AudioStreamPlayer
var _current_track := ""
var _fade_tween: Tween

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.bus = "Music" if AudioServer.get_bus_index("Music") != -1 else "Master"
	add_child(_player)

# Starts a track with a short crossfade. Does nothing if it's already playing.
func play_track(track_name: String, fade_time := 1.0) -> void:
	if track_name == _current_track and _player.playing:
		return
	var stream := _load_stream(track_name)
	if stream == null:
		return
	_current_track = track_name
	
	if _fade_tween:
		_fade_tween.kill()
	_fade_tween = create_tween()
	if _player.playing:
		_fade_tween.tween_property(_player, "volume_db", SILENT_DB, fade_time * 0.5)
	_fade_tween.tween_callback(_start_stream.bind(stream))
	_fade_tween.tween_property(_player, "volume_db", 0.0, fade_time * 0.5)

func stop_music(fade_time := 1.0) -> void:
	_current_track = ""
	if _fade_tween:
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(_player, "volume_db", SILENT_DB, fade_time)
	_fade_tween.tween_callback(_player.stop)

func _start_stream(stream: AudioStream) -> void:
	_player.stream = stream
	_player.volume_db = SILENT_DB
	_player.play()

func _load_stream(track_name: String) -> AudioStream:
	for ext in ["ogg", "mp3", "wav"]:
		var path := "%s%s.%s" % [MUSIC_DIR, track_name, ext]
		if ResourceLoader.exists(path):
			var stream: AudioStream = load(path)
			if "loop" in stream:      # backup in case the import checkbox was missed
				stream.loop = true
			return stream
	push_warning("Music: couldn't find track '%s'" % track_name)
	return null
