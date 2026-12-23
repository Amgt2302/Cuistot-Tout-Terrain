extends Node
## Écran de chargement : le food-truck roule sur une route qui se construit au fur et à mesure.
## La route = la barre de chargement. Tout est dessiné (aucune image à charger).

const MAIN := "res://scenes/main.tscn"
const SKY := Color("9ad8f5")
const MIN_TIME := 1.6        # durée mini pour voir le camion rouler
const TIPS := [
	"On fait chauffer le grill...",
	"On coupe les tomates...",
	"On fait le plein du camion...",
	"On réveille le commis...",
	"On cherche les secrets...",
	"On accroche les guirlandes...",
	"On étale la pâte à pizza...",
	"On fait mijoter le bouillon des ramens...",
]

var layer: CanvasLayer
var view: Control
var t := 0.0
var shown := 0.0           # progression affichée (0..1)
var loaded := false
var spawned := false
var leaving := 0.0          # 0 → 1 : le camion part à droite et l'écran s'efface
var wheel_a := 0.0
var last_x := 0.0
var puffs: Array = []       # [position, âge]
var tip := 0
var fast := false


func _ready() -> void:
	fast = "--autotest" in OS.get_cmdline_user_args()
	layer = CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	view = Control.new()
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.mouse_filter = Control.MOUSE_FILTER_STOP
	view.draw.connect(_draw_view)
	layer.add_child(view)
	tip = randi() % TIPS.size()
	ResourceLoader.load_threaded_request(MAIN, "", true)


func _process(delta: float) -> void:
	t += delta
	if not loaded:
		var prog := []
		var st := ResourceLoader.load_threaded_get_status(MAIN, prog)
		var p: float = prog[0] if prog.size() > 0 else 0.0
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			loaded = true
			p = 1.0
		elif st == ResourceLoader.THREAD_LOAD_FAILED or st == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			loaded = true   # on tente quand même le chargement normal
			p = 1.0
		var cap := 1.0 if fast else clampf(t / MIN_TIME, 0.0, 1.0)
		shown = move_toward(shown, minf(p * 0.85, cap * 0.85), delta * 0.9)
	elif not spawned:
		shown = move_toward(shown, 0.9, delta * 1.2)
		if shown >= 0.9 or fast:
			_spawn_main()
	else:
		shown = move_toward(shown, 1.0, delta * 1.5)
		if shown >= 1.0:
			leaving += delta / 0.55
			view.modulate.a = clampf(1.0 - (leaving - 0.35) / 0.65, 0.0, 1.0)
			if leaving >= 1.0:
				queue_free()
	if int(t / 1.8) % TIPS.size() != tip and not spawned:
		tip = int(t / 1.8) % TIPS.size()
	view.queue_redraw()


## Construire le monde bloque l'écran un instant : on affiche d'abord la route presque finie.
func _spawn_main() -> void:
	spawned = true
	view.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	var packed: PackedScene = ResourceLoader.load_threaded_get(MAIN) as PackedScene
	if packed == null:
		packed = load(MAIN) as PackedScene
	var m := packed.instantiate()
	get_tree().root.add_child(m)
	get_tree().current_scene = m
	if fast:
		queue_free()


# ------------------------------------------------------------------ dessin
func _draw_view() -> void:
	var sz := view.size
	var w := sz.x
	var h := sz.y
	# Ciel, soleil, nuages
	view.draw_rect(Rect2(Vector2.ZERO, sz), SKY)
	view.draw_circle(Vector2(w * 0.8, h * 0.16), 54.0, Color("fff3a8"))
	view.draw_circle(Vector2(w * 0.8, h * 0.16), 42.0, Color("ffe066"))
	for i in 3:
		var cx := fposmod(w * (0.15 + i * 0.37) + t * (14.0 + i * 6.0), w + 260.0) - 130.0
		var cy := h * (0.1 + 0.07 * (i % 2))
		for k in 3:
			view.draw_circle(Vector2(cx + k * 34.0, cy - (12.0 if k == 1 else 0.0)), 30.0, Color(1, 1, 1, 0.9))
	# Titre
	var font := ThemeDB.fallback_font
	_text(font, "Cuistot", Vector2(w / 2.0, h * 0.27), 86, Color.WHITE, Color("c0503a"))
	_text(font, "Tout-Terrain", Vector2(w / 2.0, h * 0.27 + 92.0), 70, Color("ffd23f"), Color("6b3a1e"))
	# Collines et herbe
	var road_y := h * 0.66
	_hill(Vector2(w * 0.2, road_y + 10.0), w * 0.45, 120.0, Color("7cc35a"))
	_hill(Vector2(w * 0.75, road_y + 10.0), w * 0.55, 160.0, Color("6ab64c"))
	view.draw_rect(Rect2(0, road_y - 20.0, w, h - road_y + 20.0), Color("74bf52"))
	view.draw_rect(Rect2(0, road_y + 90.0, w, h), Color("68b048"))
	# Route : chemin de terre à construire, puis asphalte jusqu'à la progression
	var x0 := 40.0
	var x1 := w - 40.0
	var rh := 64.0
	var ry := road_y + 6.0
	view.draw_rect(Rect2(x0, ry, x1 - x0, rh), Color("d9b98a"))
	for i in int((x1 - x0) / 46.0):
		view.draw_circle(Vector2(x0 + 20.0 + i * 46.0, ry + rh * (0.3 if i % 2 == 0 else 0.7)), 3.0, Color("b8956a"))
	var px := x0 + (x1 - x0) * shown
	if px > x0:
		view.draw_rect(Rect2(x0, ry, px - x0, rh), Color("4a4a52"))
		view.draw_rect(Rect2(x0, ry, px - x0, 6.0), Color("e8e8e8"))
		view.draw_rect(Rect2(x0, ry + rh - 6.0, px - x0, 6.0), Color("e8e8e8"))
		var dash := x0 + 10.0
		while dash < px - 10.0:
			view.draw_rect(Rect2(dash, ry + rh / 2.0 - 3.0, minf(30.0, px - 10.0 - dash), 6.0), Color("ffd23f"))
			dash += 54.0
		# Bout de route « en travaux »
		view.draw_rect(Rect2(px - 4.0, ry, 8.0, rh), Color("2f2f35"))
	# Camion : il roule sur le bout de la route, puis s'en va à droite
	var tx := px - 100.0 + leaving * leaving * (w + 300.0)   # pare-chocs avant au bout du goudron
	var moved := tx - last_x
	last_x = tx
	wheel_a += moved / 17.0
	if randf() < 0.25 and leaving < 0.8:
		puffs.append([Vector2(tx - 112.0, ry - 22.0), 0.0])
	for p in puffs:
		p[1] += get_process_delta_time()
		p[0] += Vector2(-28.0, -16.0) * get_process_delta_time()
	puffs = puffs.filter(func(p) -> bool: return p[1] < 1.0)
	for p in puffs:
		view.draw_circle(p[0], 6.0 + p[1] * 12.0, Color(1, 1, 1, 0.55 * (1.0 - p[1])))
	_truck(Vector2(tx, ry + rh * 0.5 - 4.0 + sin(t * 22.0) * 1.6))
	# Texte de chargement
	_text(font, "%d %%" % int(round(shown * 100.0)), Vector2(w / 2.0, ry + rh + 70.0), 44, Color.WHITE, Color("2f5a1e"))
	_text(font, Lang.t(TIPS[tip]), Vector2(w / 2.0, ry + rh + 122.0), 30, Color("fff8e0"), Color("2f5a1e"))


func _text(font: Font, s: String, center: Vector2, size: int, col: Color, outline: Color) -> void:
	var tw := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var pos := Vector2(center.x - tw / 2.0, center.y)
	view.draw_string_outline(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 12, outline)
	view.draw_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func _hill(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 25:
		var a := PI + PI * i / 24.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	view.draw_colored_polygon(pts, col)


## Food-truck vu de côté, l'avant à droite. `p` = point au sol sous le milieu du camion.
func _truck(p: Vector2) -> void:
	var o := p + Vector2(-100.0, -128.0)   # coin haut-gauche de la caisse
	# Ombre
	view.draw_rect(Rect2(p.x - 104.0, p.y + 8.0, 200.0, 8.0), Color(0, 0, 0, 0.18))
	# Caisse
	view.draw_rect(Rect2(o + Vector2(0, 18), Vector2(150, 102)), Color("f7f2e6"))
	view.draw_rect(Rect2(o + Vector2(0, 100), Vector2(204, 20)), Color("c0503a"))
	# Cabine (avant)
	var cab := PackedVector2Array([o + Vector2(150, 40), o + Vector2(186, 40), o + Vector2(204, 74), o + Vector2(204, 120), o + Vector2(150, 120)])
	view.draw_colored_polygon(cab, Color("f7f2e6"))
	view.draw_colored_polygon(PackedVector2Array([o + Vector2(158, 48), o + Vector2(182, 48), o + Vector2(196, 74), o + Vector2(158, 74)]), Color("8fd0ef"))
	view.draw_rect(Rect2(o + Vector2(196, 92), Vector2(8, 8)), Color("ffe066"))
	# Comptoir et fenêtre de service
	view.draw_rect(Rect2(o + Vector2(18, 44), Vector2(112, 44)), Color("5a3a26"))
	view.draw_rect(Rect2(o + Vector2(14, 86), Vector2(120, 8)), Color("8a6a4a"))
	view.draw_circle(o + Vector2(50, 74), 12.0, Color("f0a940"))
	view.draw_rect(Rect2(o + Vector2(38, 72), Vector2(24, 6)), Color("6b3a1e"))
	# Store rayé rouge/blanc
	for i in 6:
		var c := Color("e04a3a") if i % 2 == 0 else Color.WHITE
		view.draw_rect(Rect2(o + Vector2(10 + i * 21.3, 24), Vector2(21.3, 18)), c)
		view.draw_circle(o + Vector2(20.6 + i * 21.3, 42), 10.6, c)
	# Enseigne burger sur le toit
	view.draw_rect(Rect2(o + Vector2(64, 6), Vector2(6, 14)), Color("8a6a4a"))
	view.draw_circle(o + Vector2(67, -4), 18.0, Color("f0a940"))
	view.draw_rect(Rect2(o + Vector2(49, -2), Vector2(36, 5)), Color("6cc24a"))
	view.draw_rect(Rect2(o + Vector2(50, 3), Vector2(34, 6)), Color("6b3a1e"))
	view.draw_rect(Rect2(o + Vector2(50, 9), Vector2(34, 5)), Color("f0a940"))
	view.draw_rect(Rect2(o + Vector2(-6, 102), Vector2(8, 8)), Color("5a5a5a"))
	# Roues qui tournent
	for wx in [36.0, 168.0]:
		var c := o + Vector2(wx, 124)
		view.draw_circle(c, 19.0, Color("2a2a2e"))
		view.draw_circle(c, 9.0, Color("c8c8c8"))
		for k in 3:
			var a := wheel_a + k * TAU / 3.0
			view.draw_line(c, c + Vector2(cos(a), sin(a)) * 15.0, Color("c8c8c8"), 3.0)
