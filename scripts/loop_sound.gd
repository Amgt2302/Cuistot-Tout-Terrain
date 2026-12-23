class_name LoopSound
extends AudioStreamPlayer
## Bruit de machine en boucle (friture, feu, mixeur...) : il monte quand la machine travaille,
## baisse avec la distance au chef, et suit la barre « Bruitages ».

## Volume de base de chaque bruit, pour qu'ils sonnent tous au même niveau.
const LEVEL := {"crackle": -3.8, "fry": -8.3, "bubble": -5.7, "blender": -23.4, "ice": -11.3, "millwork": -10.9, "poundwork": 0.0, "grillwork": -16.9, "candy": -12.7, "cheesework": -5.9}

var active := false
var base_db := -8.0
var gain := 0.0


static func make(sound: String) -> LoopSound:
	var path := "res://audio/%s.wav" % sound
	if sound == "" or not ResourceLoader.exists(path):
		return null
	var l := LoopSound.new()
	l.stream = load(path)
	l.base_db = LEVEL.get(sound, -11.0)
	l.finished.connect(func() -> void: l.play())
	return l


func _process(delta: float) -> void:
	var want := 0.0
	var host := get_parent() as Node3D
	if active and Game.sfx_on and host != null:
		want = Sfx.distance_gain(host.global_position)
	gain = move_toward(gain, want, delta * 1.5)
	if gain <= 0.01:
		if playing:
			stop()
		return
	volume_db = linear_to_db(gain) + Sfx.vol_db(Game.sfx_vol) + base_db
	if not playing and not get_tree().paused:
		play(randf() * 5.0)
