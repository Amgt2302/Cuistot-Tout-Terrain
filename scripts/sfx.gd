extends Node
## Son : 3 musiques par monde qui s'enchaînent en fondu, une ambiance (oiseaux, vagues, vent…)
## et les bruitages (petit groupe de lecteurs pour jouer plusieurs sons en même temps).
## Un bruitage placé dans le monde (« at ») baisse avec la distance au chef et se tait quand il est loin.

const NAMES := ["jingle", "crank", "shake", "rustle", "cluck", "flip", "coin", "pop", "pick", "drop", "chop", "buy", "ach", "splash", "sizzle", "moo", "bell", "vip", "sad", "quack", "bleat", "oink", "grind", "pound", "cast", "plouf", "reel", "palm", "wave", "clac"]

## Distance (m) où le son est entier, et où il se tait.
## Collé à la machine : son entier. Il baisse ensuite, et on n'entend plus rien à 7 m.
const NEAR := 2.0
const FAR := 7.0
## Annonces du comptoir (client VIP) : on doit les entendre de plus loin.
const WIDE := ["vip", "sad"]
const WIDE_FAR := 17.0
const FADE := 2.5          # fondu entre deux musiques (s)
const MUSIC_DB := -8.0
const AMB_DB := -10.0
## Sons « d'environnement » : réglés par la barre Environnement, pas par Bruitages.
const ENV := ["jingle", "moo", "bleat", "cluck", "quack", "oink", "rustle", "wave", "clac"]

## Correction de chaque fichier (dB), mesurée à l'oreille « A » : dans tous les mondes, les musiques sont au même
## niveau, les ambiances aussi, et les bruitages aussi. Un nouveau son doit être ajouté ici.
const TRIM := {
	"ach": -7.9, "buy": -5.9, "coin": -8.4, "vip": -7.5, "sad": -2.9, "bell": -6.6, "shake": -2.3, "crank": -6.1,
	"flip": -2.5, "grind": 2.7, "pound": 6.1, "chop": 4.9, "palm": -3.4, "moo": 0.2, "cluck": -1.4, "jingle": -1.7,
	"oink": 2.7, "bleat": -7.1, "rustle": -3.3, "splash": 1.7, "cast": -0.5, "plouf": 2.5, "reel": 8.0, "quack": -3.7,
	"clac": -0.6, "wave": -5.0, "sizzle": -5.9, "pop": -3.7, "pick": 1.7, "drop": 5.4, "amb_arctic": -7.4, "amb_beach": -7.6,
	"amb_city": -7.1, "amb_country": -6.3, "amb_desert": -7.1, "amb_japan": -11.1, "music_arctic": 0.3, "music_arctic_2": -1.5, "music_arctic_3": -2.1, "music_beach": -0.7,
	"music_beach_2": -0.3, "music_beach_3": 1.3, "music_city": -1.5, "music_city_2": 0.9, "music_city_3": 1.9, "music_country": 0.2, "music_country_2": 2.5, "music_country_3": -2.6,
	"music_country_4": -1.1, "music_country_5": 0.6, "music_desert": -3.1, "music_desert_2": -0.8, "music_desert_3": -1.1, "music_japan": -0.9, "music_japan_2": 2.6, "music_japan_3": 1.0,
}

var streams := {}
var players: Array[AudioStreamPlayer] = []
var music: AudioStreamPlayer          # musique en cours
var _music_b: AudioStreamPlayer       # la suivante (pendant le fondu)
var ambience: AudioStreamPlayer
var listener: Node3D                  # le chef (posé par la scène principale)
var playlist: Array[String] = []
var _track := 0
var _fade_t := -1.0
var _next := 0
var _last := {}
var _world := ""


## Volume général du jeu : tout est baissé d'un coup (100 % dans les réglages = déjà doux).
const MASTER_DB := -13.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	AudioServer.set_bus_volume_db(0, MASTER_DB)
	for n in NAMES:
		var s: Variant = load("res://audio/%s.wav" % n)
		if s != null:
			streams[n] = s
	for i in 16:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	music = AudioStreamPlayer.new()
	_music_b = AudioStreamPlayer.new()
	for m in [music, _music_b]:
		add_child(m)
		m.finished.connect(_on_music_finished.bind(m))
	ambience = AudioStreamPlayer.new()
	ambience.finished.connect(func() -> void: ambience.play())
	add_child(ambience)
	apply_settings()


## Musiques du monde : la principale puis ses variantes (music_<monde>_2 à _5).
func _playlist_for(w: String) -> Array[String]:
	var out: Array[String] = []
	for suffix in ["", "_2", "_3", "_4", "_5"]:
		var path := "res://audio/music_%s%s.wav" % [w, suffix]
		if ResourceLoader.exists(path):
			out.append(path)
	if out.is_empty():
		out.append("res://audio/music_country.wav")
	return out


## Barre de volume (0 à 1) → décibels : chaque cran de 10 % baisse d'autant (1,8 dB). 50 % s'entend environ deux fois
## moins fort, 10 % reste audible, 0 % est muet.
static func vol_db(v: float) -> float:
	return -80.0 if v <= 0.01 else -18.0 * (1.0 - v)


## Volume d'un morceau : barre Musique + correction du fichier.
func _music_db(p: AudioStreamPlayer) -> float:
	return vol_db(Game.music_vol) + MUSIC_DB + trim_of(p.stream)


static func trim_of(s: AudioStream) -> float:
	return TRIM.get(s.resource_path.get_file().get_basename(), 0.0) if s != null else 0.0


func apply_settings() -> void:
	if _world != Game.world:
		_world = Game.world
		playlist = _playlist_for(_world)
		_track = 0
		_fade_t = -1.0
		music.stop()
		_music_b.stop()
		music.stream = load(playlist[0])
		var amb := "res://audio/amb_%s.wav" % _world
		ambience.stop()
		ambience.stream = load(amb) if ResourceLoader.exists(amb) else null
	music.volume_db = _music_db(music)
	if Game.music_on and not _headless():
		if not music.playing:
			music.play()
	else:
		music.stop()
		_music_b.stop()
		_fade_t = -1.0
	ambience.volume_db = vol_db(Game.env_vol) + AMB_DB + trim_of(ambience.stream)
	if Game.env_on and not _headless() and ambience.stream != null:
		if not ambience.playing:
			ambience.play()
	else:
		ambience.stop()


func _headless() -> bool:
	return DisplayServer.get_name() == "headless"


func _process(delta: float) -> void:
	if not music.playing or music.stream == null or playlist.size() < 2:
		return
	if _fade_t < 0.0:
		# Approche de la fin : la suivante démarre doucement par-dessus
		if music.get_playback_position() > music.stream.get_length() - FADE:
			_track = (_track + 1) % playlist.size()
			_music_b.stream = load(playlist[_track])
			_music_b.volume_db = -60.0
			_music_b.play()
			_fade_t = 0.0
		return
	_fade_t += delta
	var k: float = clamp(_fade_t / FADE, 0.0, 1.0)
	music.volume_db = _music_db(music) + linear_to_db(max(1.0 - k, 0.001))
	_music_b.volume_db = _music_db(_music_b) + linear_to_db(max(k, 0.001))
	if k >= 1.0:
		music.stop()
		var old := music
		music = _music_b
		_music_b = old
		_fade_t = -1.0


func _on_music_finished(p: AudioStreamPlayer) -> void:
	# Une seule musique (ou fondu raté) : on relance
	if p == music and Game.music_on and not _headless():
		if playlist.size() > 1:
			_track = (_track + 1) % playlist.size()
			music.stream = load(playlist[_track])
		music.volume_db = _music_db(music)
		music.play()


## Atténuation selon la distance au chef (1 = entier, 0 = muet).
func distance_gain(at: Vector3, far: float = FAR) -> float:
	if listener == null or not is_instance_valid(listener):
		return 1.0
	var d := Vector2(at.x - listener.global_position.x, at.z - listener.global_position.z).length()
	if d <= NEAR:
		return 1.0
	var k: float = clamp(1.0 - (d - NEAR) / (far - NEAR), 0.0, 1.0)
	return pow(k, 1.5)


## Joue un bruitage (au plus un même son toutes les 60 ms, pour ne pas saturer).
## at : position dans le monde (Vector3) pour un son qui baisse avec la distance, ou null pour un son d'interface.
func play(n: String, gain_db: float = 0.0, pitch_jitter: float = 0.08, at: Variant = null) -> void:
	var vol: float = Game.env_vol if n in ENV else Game.sfx_vol
	if vol <= 0.01 or not streams.has(n):
		return
	if at is Vector3:
		var g := distance_gain(at, WIDE_FAR if n in WIDE else FAR)
		if g <= 0.02:
			return
		gain_db += linear_to_db(g)
	var now := Time.get_ticks_msec()
	# Ramasser / déposer en rafale : un seul petit son tous les 0,25 s, pas de « bibibip »
	if now - int(_last.get(n, -1000)) < (250 if n == "pick" or n == "drop" else 60):
		return
	_last[n] = now
	# On prend un lecteur libre : un son en cours n'est plus jamais coupé (vache, ventes...).
	# Si les 16 sont occupés, on remplace celui qui joue depuis le plus longtemps.
	var p: AudioStreamPlayer = null
	for k in players.size():
		var c := players[(_next + k) % players.size()]
		if not c.playing:
			p = c
			break
	if p == null:
		p = players[_next]
		var best := -1.0
		for c in players:
			if c.get_playback_position() > best:
				best = c.get_playback_position()
				p = c
	_next = (players.find(p) + 1) % players.size()
	p.stream = streams[n]
	p.volume_db = gain_db + vol_db(vol) + TRIM.get(n, 0.0)
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.play()


func music_pause(on: bool) -> void:
	for m in [music, _music_b, ambience]:
		if m != null:
			m.stream_paused = on
