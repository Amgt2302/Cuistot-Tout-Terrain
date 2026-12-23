class_name GameUI
extends CanvasLayer
## Interface : argent, sac, objectif du tutoriel, messages, joystick et fenêtre « bon retour ».

const BROWN := Color(0.2, 0.11, 0.06, 0.82)

var money_label: Label
var fps_label: Label
var level_label: Label
var level_bar: ProgressBar
var popup_extra: Button
var popup_extra_cb: Callable
var boost_btn: Button
var boost_active_shown := true
var bag_label: Label
var hint_panel: PanelContainer
var hint_label: Label
var toast_label: Label
var toast_t: float = 0.0
var joy: JoyView
var popup: PanelContainer
var popup_title: Label
var popup_text: Label
var popup_open: bool = false
var shown_money: float = 0.0
var menu: GameMenu
var picker: WorldPicker
var trash_panel: TrashPanel
var pay_panel: PayPanel
var menu_btn: Button
var shop_btn: Button
var shop_dot: Label
var badge: Label
var banner: PanelContainer
var banner_title: Label
var banner_text: Label
var banner_queue: Array = []
var banner_t: float = 0.0


class JoyView extends Control:
	var base := Vector2.ZERO
	var knob := Vector2.ZERO
	var shown := false

	func _draw() -> void:
		if not shown:
			return
		draw_circle(base, 105.0, Color(1, 1, 1, 0.14))
		draw_arc(base, 105.0, 0.0, TAU, 48, Color(1, 1, 1, 0.5), 5.0, true)
		draw_circle(knob, 46.0, Color(1, 1, 1, 0.75))


## Petit burger dessiné (bouton du menu des recettes).
class BurgerIcon extends Control:
	func _draw() -> void:
		var c := size / 2.0
		var w: float = minf(size.x, size.y) * 0.62
		var top := Rect2(c.x - w / 2.0, c.y - w * 0.42, w, w * 0.34)
		draw_circle(Vector2(c.x, c.y - w * 0.12), w / 2.0, Color("f0a940"))
		draw_rect(Rect2(c.x - w / 2.0 - 2.0, c.y - w * 0.12, w + 4.0, w * 0.5), Color("8a6a4a"))
		draw_rect(Rect2(c.x - w / 2.0 - 4.0, c.y - w * 0.06, w + 8.0, w * 0.1), Color("6cc24a"))
		draw_rect(Rect2(c.x - w / 2.0, c.y + w * 0.05, w, w * 0.14), Color("6b3a1e"))
		draw_rect(Rect2(c.x - w / 2.0, c.y + w * 0.2, w, w * 0.16), Color("f0a940"))
		for i in 3:
			draw_circle(Vector2(top.position.x + w * (0.25 + 0.25 * i), c.y - w * 0.3), 2.5, Color("fff3c4"))


## Pièce dessinée (argent).
class Coin extends Control:
	func _draw() -> void:
		var c := size / 2.0
		draw_circle(c, size.x / 2.0, Color("e09a1f"))
		draw_circle(c, size.x / 2.0 - 5.0, Color("ffcf4a"))
		draw_circle(c, size.x / 2.0 - 12.0, Color("ffdd73"))


var safe_root: Control
var debug_notch := 0.0


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	safe_root = root
	_apply_safe_area.call_deferred()
	get_viewport().size_changed.connect(_apply_safe_area)

	joy = JoyView.new()
	joy.set_anchors_preset(Control.PRESET_FULL_RECT)
	joy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(joy)

	# Argent (en haut à gauche)
	var tl := HBoxContainer.new()
	tl.position = Vector2(22, 38)
	tl.add_theme_constant_override("separation", 10)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tl)
	var mp := PanelContainer.new()
	mp.add_theme_stylebox_override("panel", _style(BROWN))
	mp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl.add_child(mp)
	var mvb := VBoxContainer.new()
	mvb.add_theme_constant_override("separation", 2)
	mp.add_child(mvb)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	mvb.add_child(hb)
	var coin := Coin.new()
	coin.custom_minimum_size = Vector2(48, 48)
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(coin)
	money_label = _label("0", 46)
	hb.add_child(money_label)
	# Caddie dans la zone argent (le cadre s'agrandit avec la somme) : la boutique (boosts, crédits, améliorations)
	shop_btn = _round_button(Color("3aa57a", 0.95), func() -> void:
		Sfx.play("pop")
		menu.open("shop"))
	shop_btn.custom_minimum_size = Vector2(54, 54)
	shop_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	shop_btn.add_child(_icon("res://assets/icons/shopping_cart.svg", 9))
	shop_dot = _dot(shop_btn)
	hb.add_child(shop_btn)
	var lhb := HBoxContainer.new()
	lhb.add_theme_constant_override("separation", 10)
	mvb.add_child(lhb)
	level_label = _label("Niv. 1", 24, Color("ffd23f"))
	lhb.add_child(level_label)
	level_bar = ProgressBar.new()
	level_bar.min_value = 0.0
	level_bar.max_value = 1.0
	level_bar.show_percentage = false
	level_bar.custom_minimum_size = Vector2(110, 12)
	level_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	level_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in ["background", "fill"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, 0.18) if k == "background" else Color("ffd23f")
		sb.set_corner_radius_all(6)
		level_bar.add_theme_stylebox_override(k, sb)
	lhb.add_child(level_bar)

	# Sac (en haut à droite, sous le bouton réglages)
	var bp := PanelContainer.new()
	bp.add_theme_stylebox_override("panel", _style(BROWN))
	bp.anchor_left = 1.0
	bp.anchor_right = 1.0
	bp.offset_left = -230
	bp.offset_right = -22
	bp.offset_top = 112
	bp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bp)
	bag_label = _label("Sac 0/4", 36)
	bag_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bp.add_child(bag_label)

	# Objectif du tutoriel
	hint_panel = PanelContainer.new()
	var hs := _style(Color(1.0, 0.97, 0.88, 0.9), 20)
	hs.content_margin_left = 14
	hs.content_margin_right = 14
	hs.content_margin_top = 6
	hs.content_margin_bottom = 6
	hint_panel.add_theme_stylebox_override("panel", hs)
	hint_panel.anchor_left = 0.0
	hint_panel.anchor_right = 1.0
	hint_panel.offset_left = 30
	hint_panel.offset_right = -106
	hint_panel.offset_top = 178
	hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hint_panel)
	hint_label = _label("", 21, Color("4a2c1a"), false)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_panel.add_child(hint_label)

	# Message temporaire
	# Petit et sur deux lignes au besoin : une phrase longue ne sort jamais de l'écran
	toast_label = _label("", 28, Color("fff3c4"))
	toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast_label.offset_left = 60
	toast_label.offset_right = -60
	toast_label.anchor_left = 0.0
	toast_label.anchor_right = 1.0
	toast_label.anchor_top = 0.62
	toast_label.anchor_bottom = 0.62
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.modulate.a = 0.0
	# Toujours au-dessus des menus, sur fond sombre : sinon le message est caché par la boutique
	toast_label.z_index = 100
	var tbg := _style(Color(0.2, 0.13, 0.08, 0.92), 22)
	tbg.set_content_margin_all(14)
	toast_label.add_theme_stylebox_override("normal", tbg)
	root.add_child(toast_label)

	# Bouton RÉGLAGES (au-dessus du sac) avec pastille des quêtes prêtes
	menu_btn = Button.new()
	menu_btn.text = ""
	menu_btn.anchor_left = 1.0
	menu_btn.anchor_right = 1.0
	menu_btn.offset_left = -84
	menu_btn.offset_right = -22
	menu_btn.offset_top = 38
	menu_btn.offset_bottom = 100
	menu_btn.add_theme_font_size_override("font_size", Game.fs(32))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		menu_btn.add_theme_color_override(k, Color.WHITE)
	menu_btn.add_theme_stylebox_override("normal", _style(Color("8a6a4a", 0.9), 40))
	menu_btn.add_theme_stylebox_override("hover", _style(Color("8a6a4a", 0.9), 40))
	menu_btn.add_theme_stylebox_override("pressed", _style(Color("6a4e34"), 40))
	menu_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	menu_btn.pressed.connect(func() -> void:
		Sfx.play("pop")
		menu.open_settings())
	root.add_child(menu_btn)
	menu_btn.add_child(_icon("res://assets/icons/settings.svg", 9))
	badge = _label("", 26)
	badge.visible = false

	# Temps restant du boost en cours (visible seulement pendant un boost ; ouvre la boutique)
	boost_btn = Button.new()
	boost_btn.anchor_left = 1.0
	boost_btn.anchor_right = 1.0
	boost_btn.offset_left = -150
	boost_btn.offset_right = -22
	boost_btn.offset_top = 226
	boost_btn.offset_bottom = 316
	boost_btn.add_theme_font_size_override("font_size", Game.fs(26))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		boost_btn.add_theme_color_override(k, Color.WHITE)
	boost_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	boost_btn.pressed.connect(func() -> void:
		Sfx.play("pop")
		if GameMenu.tab_unlocked("shop"):
			menu.open("shop"))
	root.add_child(boost_btn)

	# Bandeau des succès
	banner = PanelContainer.new()
	var bst := _style(Color("fff1c4"), 26)
	bst.border_color = Color("ffc93c")
	bst.set_border_width_all(5)
	banner.add_theme_stylebox_override("panel", bst)
	bst.set_border_width_all(3)
	bst.content_margin_top = 6
	bst.content_margin_bottom = 8
	banner.anchor_left = 0.0
	banner.anchor_right = 1.0
	banner.offset_left = 30
	banner.offset_right = -106
	banner.offset_top = 178
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(banner)
	var bvb := VBoxContainer.new()
	bvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(bvb)
	banner_title = _label("", 26, Color("c0503a"), false)
	banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bvb.add_child(banner_title)
	banner_text = _label("", 21, Color("4a2c1a"), false)
	banner_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bvb.add_child(banner_text)
	banner.visible = false

	fps_label = _label("", 30, Color("9fffa0"))
	fps_label.position = Vector2(30, 330)
	root.add_child(fps_label)
	_build_popup(root)
	menu = GameMenu.new()
	menu.ui = self
	root.add_child(menu)
	picker = WorldPicker.new()
	picker.ui = self
	root.add_child(picker)
	trash_panel = TrashPanel.new()
	trash_panel.ui = self
	trash_panel.main = get_parent()
	root.add_child(trash_panel)
	pay_panel = PayPanel.new()
	pay_panel.ui = self
	pay_panel.main = get_parent()
	root.add_child(pay_panel)


func _build_popup(root: Control) -> void:
	popup = PanelContainer.new()
	var st := _style(Color(1.0, 0.96, 0.86, 0.98), 34)
	st.border_color = Color("e0953c")
	st.set_border_width_all(6)
	st.content_margin_left = 28
	st.content_margin_right = 28
	st.content_margin_top = 22
	st.content_margin_bottom = 22
	popup.add_theme_stylebox_override("panel", st)
	popup.anchor_left = 0.5
	popup.anchor_right = 0.5
	popup.anchor_top = 0.5
	popup.anchor_bottom = 0.5
	popup.offset_left = -265
	popup.offset_right = 265
	popup.offset_top = -170
	popup.offset_bottom = 170
	root.add_child(popup)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	popup.add_child(vb)
	popup_title = _label("", 36, Color("c0503a"), false)
	popup_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(popup_title)
	popup_text = _label("", 25, Color("4a2c1a"), false)
	popup_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(popup_text)
	var btn := Button.new()
	btn.text = "Super !"
	btn.add_theme_font_size_override("font_size", Game.fs(32))
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	var bs := _style(Color("5cb85c"), 26)
	btn.add_theme_stylebox_override("normal", bs)
	btn.add_theme_stylebox_override("hover", bs)
	btn.add_theme_stylebox_override("pressed", _style(Color("4a9a4a"), 26))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.custom_minimum_size = Vector2(0, 70)
	btn.pressed.connect(close_popup)
	vb.add_child(btn)
	popup_extra = Button.new()
	popup_extra.add_theme_font_size_override("font_size", Game.fs(27))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		popup_extra.add_theme_color_override(k, Color.WHITE)
	var es := _style(Color("7a5cff"), 26)
	popup_extra.add_theme_stylebox_override("normal", es)
	popup_extra.add_theme_stylebox_override("hover", es)
	popup_extra.add_theme_stylebox_override("pressed", _style(Color("6040e0"), 26))
	popup_extra.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	popup_extra.custom_minimum_size = Vector2(0, 66)
	popup_extra.pressed.connect(func() -> void:
		var cb := popup_extra_cb
		close_popup()
		if cb.is_valid():
			cb.call())
	vb.add_child(popup_extra)
	vb.move_child(popup_extra, vb.get_child_count() - 2)
	popup.visible = false


func _style(c: Color, r: int = 24) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.content_margin_left = 22
	s.content_margin_right = 22
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s


func _label(text: String, size: int, color: Color = Color.WHITE, outline: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", Game.fs(size))
	l.add_theme_color_override("font_color", color)
	if outline:
		l.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.04))
		l.add_theme_constant_override("outline_size", 10)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func fmt(v: int) -> String:
	var s := str(abs(v))
	var out := ""
	while s.length() > 3:
		out = " " + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if v < 0 else "") + s + out


func _process(delta: float) -> void:
	shown_money = lerp(shown_money, float(Game.money), 1.0 - exp(-12.0 * delta))
	if abs(shown_money - Game.money) < 0.5:
		shown_money = Game.money
	money_label.text = fmt(int(round(shown_money))) + " $"
	_update_boost_btn()
	fps_label.visible = Dev.cheats() and (Game.show_fps or Game.perf_mode)
	if fps_label.visible:
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()
	if toast_t > 0.0:
		toast_t -= delta
		toast_label.modulate.a = clamp(toast_t * 3.0, 0.0, 1.0)
	if banner_t > 0.0:
		banner_t -= delta
		if banner_t < 0.4:
			banner.modulate.a = clamp(banner_t * 2.5, 0.0, 1.0)
		if banner_t <= 0.0:
			banner.visible = false
	elif not banner_queue.is_empty():
		var b: Array = banner_queue.pop_front()
		banner_title.text = b[0]
		banner_text.text = b[1]
		banner.visible = true
		banner.modulate.a = 1.0
		banner.modulate.a = 0.0
		banner.create_tween().tween_property(banner, "modulate:a", 1.0, 0.25)
		banner_t = clampf(2.6 + (b[0].length() + b[1].length()) / 28.0, 3.2, 7.0)


## raw : texte déjà écrit pour ce monde (histoire de la campagne), on ne le traduit pas.
func show_banner(title: String, text: String, raw: bool = false) -> void:
	banner_queue.append([title if raw else WorldSkin.t(title), text if raw else WorldSkin.t(text)])


func set_level(lv: int, f: float) -> void:
	level_label.text = "Niv. %d" % lv
	level_bar.value = f


func set_badge(n: int) -> void:
	badge.text = " %d " % n if n > 0 else ""
	badge.visible = n > 0


## Le jeu ne doit pas bouger le chef quand une fenêtre est ouverte.
var _back_t := 0.0


## Encoche, poinçon, barre de navigation : toute l'interface reste dans la zone sûre de l'écran.
## (Sur PC on peut simuler une encoche : -- --notch=120)
func _apply_safe_area() -> void:
	var vp := get_viewport().get_visible_rect().size
	var top := 0.0
	var bottom := 0.0
	var left := 0.0
	var right := 0.0
	var os_name := OS.get_name()
	if os_name == "Android" or os_name == "iOS":
		var win := Vector2(DisplayServer.window_get_size())
		var safe := DisplayServer.get_display_safe_area()
		if win.x > 0 and win.y > 0 and safe.size.x > 0:
			var k := vp.y / win.y
			top = safe.position.y * k
			bottom = maxf(0.0, (win.y - safe.end.y) * k)
			left = safe.position.x * k
			right = maxf(0.0, (win.x - safe.end.x) * k)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--notch="):
			top = float(a.substr(8))
			bottom = top * 0.4
	if debug_notch > 0.0:
		top = debug_notch
		bottom = debug_notch * 0.4
	# On garde une marge mini : en dessous de ~24 px le design a déjà sa propre marge
	safe_root.offset_top = maxf(0.0, top - 24.0)
	safe_root.offset_bottom = -maxf(0.0, bottom - 10.0)
	safe_root.offset_left = left
	safe_root.offset_right = -right


## Bouton retour Android : ferme la fenêtre ouverte ; sinon il faut appuyer 2 fois pour quitter.
func go_back() -> void:
	if popup_open:
		close_popup()
	elif picker != null and picker.visible:
		picker.close()
	elif trash_panel != null and trash_panel.visible:
		trash_panel.close()
	elif pay_panel != null and pay_panel.visible:
		pay_panel.close()
	elif menu != null and menu.visible:
		menu.close()
	elif Time.get_ticks_msec() / 1000.0 - _back_t < 2.0:
		Game.save_game()
		get_tree().quit()
	else:
		_back_t = Time.get_ticks_msec() / 1000.0
		toast("Appuie encore sur retour pour quitter")


func blocking() -> bool:
	return popup_open or (menu != null and menu.visible) or (picker != null and picker.visible) or (trash_panel != null and trash_panel.visible) or (pay_panel != null and pay_panel.visible)


func over_button(pos: Vector2) -> bool:
	for b in [menu_btn, boost_btn, shop_btn]:
		if b.visible and b.get_global_rect().grow(10).has_point(pos):
			return true
	return false


func _round_button(c: Color, cb: Callable) -> Button:
	var b := Button.new()
	b.add_theme_stylebox_override("normal", _style(c, 40))
	b.add_theme_stylebox_override("hover", _style(c, 40))
	b.add_theme_stylebox_override("pressed", _style(c.darkened(0.2), 40))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(cb)
	return b


## Pastille « ! » en coin de bouton : il y a du nouveau dedans.
func _dot(parent: Control) -> Label:
	var d := _label("!", 22, Color.WHITE)
	var st := _style(Color("e03a3a"), 16)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 0
	st.content_margin_bottom = 0
	d.add_theme_stylebox_override("normal", st)
	d.position = Vector2(40, -12)
	d.visible = false
	parent.add_child(d)
	return d


func _update_menu_buttons() -> void:
	shop_btn.visible = GameMenu.tab_unlocked("shop")
	shop_dot.visible = "shop" in Game.menus_new


func _update_boost_btn() -> void:
	_update_menu_buttons()
	var left := Monet.boost_left()
	var active := left > 0.0
	boost_btn.visible = active
	if active:
		boost_btn.text = "×%d\n%s" % [Monet.mult(), Monet.fmt_time(left)]
	if active != boost_active_shown or boost_btn.get_theme_stylebox("normal") == null:
		boost_active_shown = active
		var c := Color("7a5cff") if active else Color("2fb8a8")
		for s in ["normal", "hover"]:
			boost_btn.add_theme_stylebox_override(s, _style(c))
		boost_btn.add_theme_stylebox_override("pressed", _style(c.darkened(0.15)))


func set_bag(n: int, cap: int) -> void:
	bag_label.text = "Sac %d/%d" % [n, cap]
	bag_label.add_theme_color_override("font_color", Color("ff8a7a") if n >= cap else Color.WHITE)


func set_hint(text: String) -> void:
	text = WorldSkin.t(text)
	hint_panel.visible = text != ""
	hint_label.text = text


func toast(text: String) -> void:
	text = WorldSkin.t(text)
	if toast_t > 0.6 and toast_label.text == text:
		return
	toast_label.text = text
	toast_t = maxf(1.6, text.length() * 0.05)     # les longs messages restent plus longtemps


func joy_show(base: Vector2, knob: Vector2) -> void:
	joy.shown = true
	joy.base = base
	joy.knob = knob
	joy.queue_redraw()


func joy_hide() -> void:
	joy.shown = false
	joy.queue_redraw()


func show_popup(title: String, text: String, extra: String = "", extra_cb: Callable = Callable()) -> void:
	popup_extra.visible = extra != ""
	popup_extra.text = extra
	popup_extra_cb = extra_cb
	title = WorldSkin.t(title)
	text = WorldSkin.t(text)
	popup_title.text = title
	popup_text.text = text
	popup.visible = true
	popup_open = true
	popup.scale = Vector2.ONE * 0.6
	popup.pivot_offset = popup.size / 2.0
	popup.create_tween().tween_property(popup, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func close_popup() -> void:
	popup.visible = false
	popup_open = false


## Icône (SVG libre, Material Symbols) centrée dans un bouton rond.
func _icon(path: String, margin: int) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = load(path)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = margin
	tr.offset_top = margin
	tr.offset_right = -margin
	tr.offset_bottom = -margin
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr
