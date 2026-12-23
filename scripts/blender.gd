class_name Blender
extends Processor
## Mixeur de la Plage : une réserve pour chaque fruit coupé, et un mini-menu pour choisir le smoothie.
## AUTO : il prépare tout seul le parfum qui manque. Sinon, le fruit choisi passe en premier.

const FRUITS := ["potato_cut", "salad", "tomato_slice"]
const OUT := {"potato_cut": "fries", "salad": "fries_banana", "tomato_slice": "fries_straw"}
const COLORS := {"potato_cut": Color("ff9f24"), "salad": Color("ffe27a"), "tomato_slice": Color("ff6a86")}
const MENU_R := 1.9

var stock := {"potato_cut": 0, "salad": 0, "tomato_slice": 0}
var chosen := ""               # "" = AUTO
var current := ""              # fruit en train d'être mixé
var jar_mat: StandardMaterial3D
var menu: PanelContainer
var buttons := {}
var counts := {}


func _ready() -> void:
	super()
	jar_mat = StandardMaterial3D.new()
	jar_mat.roughness = 0.35
	jar_mat.albedo_color = COLORS["tomato_slice"]
	(model.get_node("Jar") as MeshInstance3D).material_override = jar_mat
	_build_menu()


func _player_here(r: float) -> bool:
	return main.player != null and main.flat_dist(main.player.position, zone) < r


## On passe dessus avec des fruits coupés : il les prend (AUTO : tous, sinon seulement le parfum choisi).
func accepts(item: String) -> bool:
	return has_room(item) and (chosen == "" or item == chosen)


func has_room(item: String) -> bool:
	return stock.has(item) and int(stock[item]) < max_in


## Smoothies de ce parfum déjà prêts (barnum, frigos, par terre).
func _smoothies(out: String) -> int:
	return main.counter.count(out) + main.counter.in_reserve(out) + main.count_pickups_type(out)


func deposit(item: String) -> void:
	stock[item] = int(stock[item]) + 1
	count_in += 1


func choose(item: String) -> void:
	chosen = item
	Sfx.play("pop", -2.0)
	if item != "" and int(stock[item]) == 0:
		main.ui.toast({"potato_cut": "Apporte des ananas coupés", "salad": "Apporte des bananes coupées", "tomato_slice": "Apporte des fraises coupées"}[item])
	_refresh_menu()


## Prochain fruit : celui choisi, sinon (AUTO) le parfum qui manque le plus au barnum.
func _next() -> String:
	if chosen != "" and int(stock[chosen]) > 0:
		return chosen
	var best := ""
	var low := 999
	for f: String in FRUITS:
		var n := _smoothies(OUT[f])
		if int(stock[f]) > 0 and n < low and main.room_for(OUT[f]) > 0 and main.count_pickups_type(OUT[f]) < 4:
			best = f
			low = n
	return best


func spawn_output(item: String, from_local: Vector3) -> void:
	Game.add_stat("made_fries")
	var to := out_spot + Vector3(randf_range(-0.25, 0.25), 0, randf_range(-0.2, 0.2))
	main.spawn_pickup(item, to_global(from_local), to)


func _process(delta: float) -> void:
	_update_menu()
	var full := output_blocked()
	if loop != null:
		loop.active = count_in > 0 and not full
	if full:
		label.text = WorldSkin.t(title + "\nPLEIN !")
		gauge.put(-1.0)
		return
	if current == "":
		current = _next()
		t = 0.0
	if current == "":
		if chosen != "":
			jar_mat.albedo_color = jar_mat.albedo_color.lerp(COLORS[chosen], minf(delta * 6.0, 1.0))
		gauge.put(-1.0)
		label.text = WorldSkin.t(title) + ("\n%d" % count_in if count_in > 0 else "")
		return
	t += delta
	jar_mat.albedo_color = jar_mat.albedo_color.lerp(COLORS[current], minf(delta * 6.0, 1.0))
	model.scale = Vector3.ONE * (1.0 + sin(t * 9.0) * 0.015)
	label.text = "%s\n%d" % [WorldSkin.t(title), count_in]
	gauge.put(t / duration)
	if t >= duration:
		stock[current] = int(stock[current]) - 1
		count_in -= 1
		made += 1
		bump(model)
		spawn_output(OUT[current], Vector3(0, 1.2, 0.4))
		current = ""


# --------------------------------------------------------------- mini-menu

func _build_menu() -> void:
	menu = PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1.0, 0.97, 0.9, 0.96)
	st.set_corner_radius_all(22)
	st.set_content_margin_all(8)
	menu.add_theme_stylebox_override("panel", st)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	menu.add_child(row)
	for f: String in FRUITS:
		var b := Button.new()
		b.custom_minimum_size = Vector2(92, 102)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(choose.bind(f))
		row.add_child(b)
		var pic := TextureRect.new()
		pic.texture = _picture(f)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.set_anchors_preset(Control.PRESET_FULL_RECT)
		pic.offset_top = 4
		pic.offset_bottom = -30
		b.add_child(pic)
		var l := Label.new()
		l.add_theme_font_size_override("font_size", Game.fs(24))
		l.add_theme_color_override("font_color", Color("5a3d1e"))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		l.offset_top = -36
		l.offset_bottom = -2
		b.add_child(l)
		buttons[f] = b
		counts[f] = l
	var auto := Button.new()
	auto.custom_minimum_size = Vector2(88, 102)
	auto.focus_mode = Control.FOCUS_NONE
	auto.text = "AUTO"
	auto.add_theme_font_size_override("font_size", Game.fs(24))
	for k: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		auto.add_theme_color_override(k, Color("5a3d1e"))
	auto.pressed.connect(choose.bind(""))
	row.add_child(auto)
	row.move_child(auto, 0)
	buttons[""] = auto
	menu.visible = false
	main.ui.add_child(menu)
	main.ui.move_child(menu, 0)     # sous les fenêtres du jeu
	_refresh_menu()


## Petite photo 3D du fruit (rendue une seule fois).
func _picture(f: String) -> Texture2D:
	var vp := SubViewport.new()
	vp.size = Vector2i(160, 160)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var n := Node3D.new()
	match f:
		"potato_cut":
			BeachPlants.pineapple(n, Vector3(0, -0.36, 0), 1.0)
		"salad":
			BeachPlants.banana(n, Vector3(-0.27, 0.07, 0), Vector3.ZERO, 1.45)
			BeachPlants.banana(n, Vector3(-0.27, 0.13, -0.08), Vector3(0, 8, 12), 1.4, Color("ffc814"))
		_:
			BeachPlants.strawberry(n, Vector3(0, -0.02, 0), Vector3(12, 0, -14), 2.1)
	Models.gloss(n)
	vp.add_child(n)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 25, 0)
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 0.84
	cam.position = Vector3(0, 0.0, 2)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.6
	cam.environment = env
	vp.add_child(cam)
	add_child(vp)
	return vp.get_texture()


func _refresh_menu() -> void:
	for f: String in buttons:
		var st := StyleBoxFlat.new()
		st.bg_color = Color("d8f3c4") if f == chosen else Color("fffdf6")
		st.border_color = Color("4fae35") if f == chosen else Color("e6d8bd")
		st.set_border_width_all(5 if f == chosen else 2)
		st.set_corner_radius_all(17)
		for s: String in ["normal", "hover", "pressed"]:
			(buttons[f] as Button).add_theme_stylebox_override(s, st)


func _update_menu() -> void:
	var on: bool = _player_here(MENU_R) and not main.ui.blocking()
	if on and not menu.visible:
		_refresh_menu()
	menu.visible = on
	if not on:
		return
	for f: String in FRUITS:
		(counts[f] as Label).text = "%d/%d" % [stock[f], max_in]
	var cam: Camera3D = main.camera
	var p := cam.unproject_position(global_position + Vector3(0, 3.0, 0))
	var view := menu.get_viewport_rect().size
	menu.position = Vector2(clampf(p.x - menu.size.x / 2.0, 12.0, view.x - menu.size.x - 12.0), clampf(p.y - menu.size.y, 190.0, view.y - 420.0))


func _exit_tree() -> void:
	if is_instance_valid(menu):
		menu.queue_free()
