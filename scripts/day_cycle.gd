class_name DayCycle
extends Node
## Cycle matin / jour / coucher de soleil / soirée / nuit, en douceur : la nuit est tamisée (lanternes et
## lampes allumées), jamais noire, on voit toujours bien.
## Un cycle dure 24 min et suit l'horloge réelle (le moment de la journée continue jeu fermé).
## Réglage « Cycle jour / soir » dans les Paramètres : coupé = grand jour tout le temps.

const CYCLE := 1440.0      # 24 min
## Étapes : [début (0..1), nom, teinte du soleil, force du soleil, lumière ambiante, teinte du ciel (haut),
##           teinte de l'horizon, hauteur du soleil (degrés), direction (degrés)]
## Matin 0 → 0.1, jour 0.1 → 0.66, coucher 0.66 → 0.78, soirée 0.78 → 0.85, nuit 0.85 → 0.97.
const KEYS := [
	[0.00, "matin",   Color("ffdcb8"), 1.0, 0.95, Color("b8c4f0"), Color("ffd8c0"), -28.0, 70.0],
	[0.10, "jour",    Color.WHITE,     1.00, 1.00, Color.WHITE,     Color.WHITE,     -48.0, 32.0],
	[0.62, "jour",    Color.WHITE,     1.00, 1.00, Color.WHITE,     Color.WHITE,     -48.0, -10.0],
	[0.72, "coucher", Color("ffc49a"), 1.0, 0.95, Color("9a9ad8"), Color("ffb090"), -26.0, -50.0],
	[0.80, "soirée",  Color("d4dcff"), 0.8, 0.9, Color("6a78c8"), Color("d8c0e8"), -38.0, -80.0],
	[0.86, "nuit",    Color("9aaaf0"), 0.5, 0.64, Color("24306a"), Color("4a4a88"), -55.0, -120.0],
	[0.95, "nuit",    Color("9aaaf0"), 0.5, 0.64, Color("24306a"), Color("4a4a88"), -55.0, 150.0],
	[1.00, "matin",   Color("ffdcb8"), 1.0, 0.95, Color("b8c4f0"), Color("ffd8c0"), -28.0, 70.0],
]

## Lumières de nuit : matériaux qui brillent (lanternes, lampes, guirlandes) et vraies lampes (peu, en mode beau).
static var glows: Array = []        # [matériau, énergie de jour]
static var lamps: Array = []        # [OmniLight3D, énergie de nuit]
const MAX_LAMPS := 7
var night := 0.0                    # 0 = jour, 1 = pleine nuit

var sun: DirectionalLight3D
var env: Environment
var sky: ProceduralSkyMaterial
var base := {}
var frozen := false        # captures d'écran des tests : toujours en plein jour
var t_override := -1.0     # tests : forcer un moment (0..1)


## Un matériau qui brille plus fort la nuit.
static func glow(m: Material) -> void:
	var sm := m as StandardMaterial3D
	if sm != null and sm.emission_enabled:
		glows.append([sm, sm.emission_energy_multiplier])


## Une vraie lumière chaude, allumée la nuit (pas en mode économie, au plus MAX_LAMPS).
static func lamp(parent: Node3D, pos: Vector3, c: Color = Color("ffc878"), energy: float = 1.6, rng: float = 6.0) -> void:
	if lamps.size() >= MAX_LAMPS:
		return
	var l := OmniLight3D.new()
	l.light_color = c
	l.omni_range = rng
	l.omni_attenuation = 1.4
	l.light_energy = 0.0
	l.shadow_enabled = false
	l.visible = false
	l.position = pos
	parent.add_child(l)
	lamps.append([l, energy])


static func reset() -> void:
	glows.clear()
	lamps.clear()


func setup(root: Node) -> void:
	sun = root.get_node_or_null("Sun") as DirectionalLight3D
	var we := root.get_node_or_null("WorldEnv") as WorldEnvironment
	if sun == null or we == null:
		return
	env = we.environment
	sky = env.sky.sky_material as ProceduralSkyMaterial
	base = {
		"sun_col": sun.light_color, "sun_e": sun.light_energy, "amb": env.ambient_light_energy,
		"top": sky.sky_top_color, "hor": sky.sky_horizon_color, "ghor": sky.ground_horizon_color,
		"fog": env.fog_light_color, "rot": sun.rotation_degrees,
	}
	frozen = "--autotest" in OS.get_cmdline_user_args()


## Moment de la journée (0..1).
func phase() -> float:
	if t_override >= 0.0:
		return t_override
	return fposmod(Time.get_unix_time_from_system(), CYCLE) / CYCLE


static func phase_name(t: float) -> String:
	for i in range(KEYS.size() - 1, -1, -1):
		if t >= float(KEYS[i][0]):
			return KEYS[i][1]
	return "jour"


## Soirée ou coucher de soleil : les lanternes et guirlandes brillent.
func is_evening() -> bool:
	var n := phase_name(phase())
	return Game.day_cycle and (not frozen or t_override >= 0.0) and (n == "soirée" or n == "coucher" or n == "nuit")


func _process(_delta: float) -> void:
	if sun == null:
		return
	if not Game.day_cycle or (frozen and t_override < 0.0):
		_apply(KEYS[1])
		_lights(0.0)
		return
	var t := phase()
	# Nuit : 0 en journée, monte pendant la soirée, 1 la nuit, redescend au matin
	var nf := 0.0
	if t > 0.76:
		nf = clampf((t - 0.76) / 0.1, 0.0, 1.0) * clampf((1.0 - t) / 0.04, 0.0, 1.0)
	elif t < 0.04:
		nf = 0.0
	_lights(nf)
	for i in KEYS.size() - 1:
		var a: Array = KEYS[i]
		var b: Array = KEYS[i + 1]
		if t >= float(a[0]) and t <= float(b[0]):
			var k := smoothstep(0.0, 1.0, (t - float(a[0])) / max(float(b[0]) - float(a[0]), 0.0001))
			_apply([0.0, "", (a[2] as Color).lerp(b[2], k), lerpf(a[3], b[3], k), lerpf(a[4], b[4], k),
				(a[5] as Color).lerp(b[5], k), (a[6] as Color).lerp(b[6], k), lerpf(a[7], b[7], k), lerp_angle(deg_to_rad(a[8]), deg_to_rad(b[8]), k)], true)
			return


func _lights(nf: float) -> void:
	if absf(nf - night) < 0.01 and not (nf == 0.0 and night != 0.0):
		return
	night = nf
	for g in glows:
		var m := g[0] as StandardMaterial3D
		if is_instance_valid(m):
			m.emission_energy_multiplier = float(g[1]) * (1.0 + 1.6 * nf)
	var on := nf > 0.02 and not Game.low_quality()
	for l in lamps:
		var o := l[0] as OmniLight3D
		if is_instance_valid(o):
			o.visible = on
			o.light_energy = float(l[1]) * nf


func _apply(key: Array, yaw_rad: bool = false) -> void:
	var tint: Color = key[2]
	sun.light_color = (base["sun_col"] as Color) * tint
	sun.light_energy = float(base["sun_e"]) * float(key[3])
	env.ambient_light_energy = float(base["amb"]) * float(key[4])
	sky.sky_top_color = (base["top"] as Color) * (key[5] as Color)
	sky.sky_horizon_color = (base["hor"] as Color) * (key[6] as Color)
	sky.ground_horizon_color = (base["ghor"] as Color) * (key[6] as Color)
	env.fog_light_color = (base["fog"] as Color) * (key[6] as Color)
	var yaw: float = key[8] if yaw_rad else deg_to_rad(float((base["rot"] as Vector3).y))
	if not yaw_rad and str(key[1]) == "jour":
		yaw = deg_to_rad(float((base["rot"] as Vector3).y))
	sun.rotation = Vector3(deg_to_rad(float(key[7])), yaw, 0.0)
