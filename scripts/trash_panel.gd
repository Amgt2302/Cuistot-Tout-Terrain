class_name TrashPanel
extends GameMenu
## Poubelle : on choisit ce qu'on jette dans son sac (un objet, tout un type, ou tout).

const NAMES := {
	"raw_steak": "Viande crue", "steak": "Steak", "lettuce": "Laitue", "tomato": "Tomate", "potato": "Patate",
	"potato_cut": "Patates coupées", "fries": "Frites", "fries_banana": "Smoothie banane", "fries_straw": "Smoothie fraise", "wheat": "Blé", "flour": "Farine", "bread": "Pain",
	"burger": "Burger", "salad": "Salade", "tomato_slice": "Tomate coupée", "mushroom": "Champignon",
	"mushroom_slice": "Champi coupé", "milk": "Lait", "cheese": "Fromage", "fish": "Poisson cru", "fish_fried": "Poisson frit",
}
const RED := Color("c0503a")

var main: Node


static func item_name(t: String) -> String:
	if WorldSkin.beach() and (t in Recipes.FLAVORS):
		return Recipes.label_of(t)
	return WorldSkin.t(String(NAMES.get(t, t.capitalize())))


func _ready() -> void:
	var st := _box(CREAM, 34)
	st.border_color = Color("4f8a5b")
	st.set_border_width_all(6)
	st.content_margin_left = 22
	st.content_margin_right = 22
	st.content_margin_top = 22
	st.content_margin_bottom = 22
	add_theme_stylebox_override("panel", st)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 26
	offset_right = -26
	offset_top = 160
	offset_bottom = -120
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	add_child(vb)
	var top := HBoxContainer.new()
	vb.add_child(top)
	title_label = _label(WorldSkin.t("POUBELLE"), 44, Color("3f7a4b"))
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title_label)
	top.add_child(_button("Fermer", GREY, func() -> void: close(), 32, Vector2(170, 70)))
	var sub := _label("Choisis ce que tu jettes. Le reste reste dans ton sac.", 26, INK)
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
	vb.add_child(_button("TOUT JETER", RED, func() -> void:
		main.trash_throw("", 999)
		close(), 32, Vector2(0, 76)))
	visible = false


func open(_which: String = "") -> void:
	visible = true
	pivot_offset = size / 2.0
	scale = Vector2.ONE * 0.85
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	show_tab("")


## Une ligne par sorte d'objet du sac : nom × nombre, « 1 » et « TOUT ».
func show_tab(_id: String) -> void:
	for c in list_box.get_children():
		c.queue_free()
	var counts := {}
	var order: Array = []
	for t in main.player.stack:
		if not counts.has(t):
			counts[t] = 0
			order.append(t)
		counts[t] += 1
	if order.is_empty():
		close()
		return
	for t in order:
		var p := PanelContainer.new()
		var st := _box(Color(1, 1, 1, 0.8), 22)
		st.content_margin_left = 22
		st.content_margin_right = 14
		st.content_margin_top = 10
		st.content_margin_bottom = 10
		p.add_theme_stylebox_override("panel", st)
		list_box.add_child(p)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		p.add_child(hb)
		var name_l := _label("%s  × %d" % [item_name(t), counts[t]], 32, INK)
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hb.add_child(name_l)
		var tt: String = t
		hb.add_child(_button("1", ORANGE, func() -> void:
			main.trash_throw(tt, 1)
			show_tab(""), 30, Vector2(110, 70)))
		if counts[t] > 1:
			hb.add_child(_button("TOUT", RED, func() -> void:
				main.trash_throw(tt, 999)
				show_tab(""), 28, Vector2(130, 70)))
