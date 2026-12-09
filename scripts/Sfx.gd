extends Node
## Audio: música con fundido y efectos con limitador por evento.
const MUSIC := {"hub": "res://assets/audio/music/hub.ogg", "mision": "res://assets/audio/music/mision.ogg", "jefe": "res://assets/audio/music/jefe.ogg"}
const FADE := 1.2

var _sfx_cache := {}
var _last := {}
var _pool: Array = []
var _music: Array = []
var _cur := -1
var _track := ""
var _opts

func _ready() -> void:
	_opts = preload("res://scripts/Opts.gd")
	Engine.set_meta("sfx", self)
	for n in ["Music", "SFX"]:
		if AudioServer.get_bus_index(n) < 0:
			AudioServer.add_bus()
			var i := AudioServer.get_bus_count() - 1
			AudioServer.set_bus_name(i, n)
			AudioServer.set_bus_send(i, "Master")
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	for i in 2:
		var m := AudioStreamPlayer.new()
		m.bus = "Music"
		m.volume_db = -80.0
		add_child(m)
		_music.append(m)
	refresh_volumes()

static func _db(v: float) -> float:
	return -80.0 if v <= 0.001 else linear_to_db(v)

func refresh_volumes() -> void:
	var muted: bool = _opts.get_opt("muted")
	AudioServer.set_bus_volume_db(0, -80.0 if muted else _db(float(_opts.get_opt("master"))))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), _db(float(_opts.get_opt("music"))))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), _db(float(_opts.get_opt("sfx"))))

func play(name: String, gap: float = 0.06) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last.get(name, -9.0)) < gap:
		return
	_last[name] = now
	if not _sfx_cache.has(name):
		var path := "res://assets/audio/sfx/%s.ogg" % name
		_sfx_cache[name] = load(path) if ResourceLoader.exists(path) else null
	var st = _sfx_cache[name]
	if st == null:
		return
	for p in _pool:
		if not p.playing:
			p.stream = st
			p.pitch_scale = randf_range(0.92, 1.08)
			p.play()
			return

## Reproduce una de varias variantes al azar.
func play_any(names: Array, gap: float = 0.06) -> void:
	play(names[randi() % names.size()], gap)

func music(track: String) -> void:
	if track == _track or not MUSIC.has(track):
		return
	_track = track
	var old: AudioStreamPlayer = _music[_cur] if _cur >= 0 else null
	_cur = (_cur + 1) % 2
	var nw: AudioStreamPlayer = _music[_cur]
	var st: AudioStream = load(MUSIC[track])
	if st is AudioStreamOggVorbis:
		st.loop = true
	nw.stream = st
	nw.volume_db = -80.0
	nw.play()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(nw, "volume_db", 0.0, FADE)
	if old and old.playing:
		tw.tween_property(old, "volume_db", -80.0, FADE)
		tw.chain().tween_callback(old.stop)
