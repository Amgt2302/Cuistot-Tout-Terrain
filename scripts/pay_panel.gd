class_name PayPanel
extends GameMenu
## Coin repos : on coche les employés à payer et on choisit la durée (10, 20, 30 min ou 1 h).

const RED := Color("c0503a")
const BLUE := Color("3a7bd5")

var main: Node
var chosen: Array = []          # employés cochés
var secs: float = Staff.HOUR    # durée choisie
var pay_btn: Button
var dur_row: HBoxContainer


func _ready() -> void:
	var st := _box(CREAM, 34)
	st.border_color = Color("e0953c")
	st.set_border_width_all(6)
	st.content_margin_left = 22
	st.content_margin_right = 22
	st.content_margin_top = 22
	st.content_margin_bottom = 22
	add_theme_stylebox_override("panel", st)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 26
	offset_right = -26
	offset_top = 140
	offset_bottom = -90
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	add_child(vb)
	var top := HBoxContainer.new()
	vb.add_child(top)
	title_label = _label("Payer l'équipe", 42, Color("c0503a"))
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title_label)
	top.add_child(_button("Fermer", GREY, func() -> void: close(), 32, Vector2(170, 70)))
	var sub := _label("Coche qui tu payes, puis choisis combien de temps ils travaillent.", 26, INK)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(sub)
	dur_row = HBoxContainer.new()
	dur_row.add_theme_constant_override("separation", 10)
	vb.add_child(dur_row)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 10)
	GameMenu.fill_scroll(scroll, list_box)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 12)
	vb.add_child(bottom)
	var all_b := _button("TOUT LE MONDE", BLUE, func() -> void:
		chosen = Staff.hired().filter(func(id: String) -> bool: return Staff.can_pay(id, secs))
		show_tab(""), 28, Vector2(0, 76))
	all_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(all_b)
	pay_btn = _button("PAYER", GREEN, func() -> void: _pay(), 30, Vector2(0, 76))
	pay_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(pay_btn)
	visible = false


func open(_which: String = "") -> void:
	# Par défaut : ceux qui dorment (sinon personne)
	chosen = Staff.resting()
	_fit_budget()
	visible = true
	pivot_offset = size / 2.0
	scale = Vector2.ONE * 0.85
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	show_tab("")


## Propose d'office ce que le joueur peut payer : 1 h si possible, sinon moins longtemps, sinon moins de monde.
func _fit_budget() -> void:
	secs = Staff.DURATIONS[0]
	for d: float in Staff.DURATIONS:
		if Staff.cost_for(chosen, d) <= Game.money:
			secs = d
	chosen.sort_custom(func(a: String, b: String) -> bool: return Staff.price(a, secs) < Staff.price(b, secs))
	while chosen.size() > 1 and Staff.cost_for(chosen, secs) > Game.money:
		chosen.pop_back()


func show_tab(_id: String) -> void:
	for c in dur_row.get_children():
		c.queue_free()
	for d in Staff.DURATIONS:
		var dd: float = d
		var b := _button(Staff.fmt_secs(dd), ORANGE if is_equal_approx(dd, secs) else GREY, func() -> void:
			secs = dd
			show_tab(""), 28, Vector2(0, 70))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dur_row.add_child(b)
	for c in list_box.get_children():
		c.queue_free()
	for id in Staff.hired():
		_row(id)
	var cost := Staff.cost_for(chosen, secs)
	pay_btn.text = "PAYER  %s $" % GameUI.fmt(cost) if cost > 0 else "PAYER"


func _row(id: String) -> void:
	var on: bool = id in chosen
	var ok := Staff.can_pay(id, secs)
	var p := PanelContainer.new()
	var st := _box(Color(0.86, 0.96, 0.84, 0.95) if on else Color(1, 1, 1, 0.8), 22)
	st.content_margin_left = 18
	st.content_margin_right = 14
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	p.add_theme_stylebox_override("panel", st)
	list_box.add_child(p)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	p.add_child(hb)
	var box := _button("✓" if on else "", GREEN if on else GREY, func() -> void:
		if id in chosen:
			chosen.erase(id)
		elif ok:
			chosen.append(id)
		show_tab(""), 34, Vector2(70, 70))
	hb.add_child(box)
	var state := "dort" if not Staff.active(id) else "encore " + Staff.fmt_left(id)
	var txt := "%s  •  %s" % [String(Staff.NAMES[id]).capitalize(), state]
	var l := _label(txt, 28, INK)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hb.add_child(l)
	var price := _label(("%s $" % GameUI.fmt(Staff.price(id, secs))) if ok else "déjà 2 h", 28, INK if ok else GREY)
	price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hb.add_child(price)


func _pay() -> void:
	var ids := chosen.filter(func(id: String) -> bool: return Staff.can_pay(id, secs))
	if ids.is_empty():
		ui.toast("Coche au moins un employé")
		return
	var cost := Staff.cost_for(ids, secs)
	if Game.money < cost:
		ui.toast("Pas assez d'argent : il faut %s $" % GameUI.fmt(cost))
		return
	main.pay_staff(ids, secs)
	close()
