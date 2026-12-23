class_name WorldPicker
extends GameMenu
## Écran du portail : choisir un monde, ouvrir un nouveau monde (grosse somme), voyager.

signal go(world: String)


func _ready() -> void:
	var st := _box(CREAM, 34)
	st.border_color = Color("7a5cff")
	st.set_border_width_all(6)
	st.content_margin_left = 22
	st.content_margin_right = 22
	st.content_margin_top = 22
	st.content_margin_bottom = 22
	add_theme_stylebox_override("panel", st)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 26
	offset_right = -26
	offset_top = 120
	offset_bottom = -60
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	add_child(vb)
	var top := HBoxContainer.new()
	vb.add_child(top)
	title_label = _label("Portail magique", 44, Color("6a3fd0"))
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title_label)
	top.add_child(_button("Fermer", Color("c0503a"), func() -> void: close(), 32, Vector2(170, 70)))
	var sub := _label("Choisis ton monde. Un monde ouvert le reste pour toujours !", 26, INK)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(sub)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 12)
	GameMenu.fill_scroll(scroll, list_box)
	visible = false


func open(_which: String = "") -> void:
	visible = true
	pivot_offset = size / 2.0
	scale = Vector2.ONE * 0.85
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	show_tab("")


var _confirm := ""   # monde dont on attend la confirmation d'achat


func show_tab(_id: String) -> void:
	for c in list_box.get_children():
		c.queue_free()
	for w in Game.PORTAL_WORLDS:
		_world_card(w)


func close() -> void:
	_confirm = ""
	super.close()


func _world_card(w: String) -> void:
	var here: bool = w == Game.world
	var open_w: bool = w in Game.portals_open and Game.playable(w)
	var exists: bool = Game.playable(w)
	var info: Dictionary = Game.WORLD_INFO.get(w, {})
	var p := PanelContainer.new()
	var st := _box(Color(0.93, 0.88, 1.0, 0.95) if here else Color(1, 1, 1, 0.8), 22)
	st.border_color = info.get("color", GREY)
	st.border_width_left = 12
	st.content_margin_left = 22
	st.content_margin_right = 14
	st.content_margin_top = 14
	st.content_margin_bottom = 14
	p.add_theme_stylebox_override("panel", st)
	list_box.add_child(p)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	p.add_child(vb)
	var wname: String = Game.WORLD_NAMES.get(w, w)
	wname = wname.substr(0, 1).to_upper() + wname.substr(1)
	var head := HBoxContainer.new()
	vb.add_child(head)
	var tl := _label(wname + ("  ★" if w in Game.worlds_done else ""), 34, INK)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(tl)
	if here:
		_side(head, _button("ICI", GREY, func() -> void: pass, 26, Vector2(170, 70)))
	elif open_w:
		_side(head, _button("Y ALLER", GREEN, func() -> void: _go(w), 28, Vector2(170, 70)))
	elif not exists:
		_side(head, _button("BIENTÔT", GREY, func() -> void: pass, 24, Vector2(170, 70)))
	_line(vb, String(info.get("desc", Game.WORLD_TAGS.get(w, ""))), 24, INK)
	if open_w or not exists:
		return
	# Monde pas encore ouvert : ce qu'on y trouve, les conditions, le prix
	_line(vb, "Gameplay : " + String(info.get("mech", "")), 22, Color(INK, 0.75))
	_line(vb, "Au menu : " + String(info.get("menu", "")), 22, Color(INK, 0.75))
	var ok := Campaign.can_open(w)
	for ch in Campaign.trip_checks(w):
		_line(vb, ("✓  " if ch[1] else "✗  ") + String(ch[0]) + ("" if ch[2] == "" else "  (" + String(ch[2]) + ")"), 22, GREEN if ch[1] else Color("c0503a"))
	var price: int = Game.WORLD_PRICES[w]
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	vb.add_child(row)
	if _confirm == w and ok:
		row.add_child(_button("Annuler", GREY, func() -> void:
			_confirm = ""
			show_tab(""), 24, Vector2(150, 76)))
		row.add_child(_button("CONFIRMER\n%s $" % GameUI.fmt(price), Color("7a5cff"), func() -> void: _buy(w), 24, Vector2(210, 86)))
	else:
		row.add_child(_button("OUVRIR\n%s $" % GameUI.fmt(price), Color("7a5cff") if ok else GREY, func() -> void: _ask(w), 24, Vector2(210, 86)))


func _line(vb: VBoxContainer, t: String, size: int, c: Color) -> void:
	var l := _label(t, size, c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 100
	vb.add_child(l)


func _side(hb: HBoxContainer, b: Button) -> void:
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(b)


## 1er appui : on explique ce qui manque, ou on demande confirmation (jamais d'achat en un seul appui).
func _ask(w: String) -> void:
	for ch in Campaign.trip_checks(w):
		if not ch[1]:
			ui.toast(String(ch[0]) + ("" if ch[2] == "" else " : " + String(ch[2])))
			return
	_confirm = w
	Sfx.play("pop")
	show_tab("")


func _buy(w: String) -> void:
	if _confirm != w:
		return
	_confirm = ""
	if Game.open_world(w):
		Sfx.play("ach")
		_go(w)
	else:
		ui.toast("Conditions non remplies")
		show_tab("")


func _go(w: String) -> void:
	visible = false
	go.emit(w)


## Pas de traduction par monde ici : les noms de mondes restent tels quels.
func _label(t: String, size: int, c: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", Game.fs(size))
	l.add_theme_color_override("font_color", c)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l
