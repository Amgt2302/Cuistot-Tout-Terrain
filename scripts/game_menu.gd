class_name GameMenu
extends PanelContainer
## Menu du jeu : Succès, Quêtes du jour, Boutique, Son.

signal bought(id: String)
signal sound_changed
signal closed
signal hat_changed

const CREAM := Color(1.0, 0.96, 0.86, 0.98)
const INK := Color("4a2c1a")
const GREEN := Color("5cb85c")
const ORANGE := Color("e0953c")
const GREY := Color("b9ad9c")

## Onglets du panneau-menu, débloqués petit à petit (le panneau-ardoise devant le camion affiche « ! »).
const TABS := [["recipes", "Recettes"], ["quests", "Campagne"], ["ach", "Succès"], ["shop", "Boutique"], ["hats", "Tenue"]]
## Message personnel du créateur, affiché dans les crédits.
const CREATOR_NOTE := [
	"À l'heure où l'IA fait tout, je rêvais de créer un jeu à la main, à l'ancienne.",
	"Ce projet perso est né il y a plusieurs années, mais je n'avais jamais trouvé le temps ni la motivation de le sortir : trop de tests à faire à la main, et la 3D, ce n'est pas mon domaine.",
	"Merci à Claude pour son aide sur ces deux points, pour ses idées de mondes et d'améliorations... et pour m'avoir débloqué dans bien des situations, ahah !",
	"Le code vient de moi et de Claude. Les modèles 3D viennent de Claude et de packs libres trouvés sur Internet.",
	"Grâce à l'IA, ce vieux projet voit enfin le jour. Merci d'y jouer, et bon appétit !",
	"— Amgt",
]
const UNLOCK_LEVEL := {"ach": 2, "shop": 3, "hats": 4}
## Chaque bouton ouvre SON menu : panneau-ardoise (campagne, succès, tenue), burger (recettes),
## caddie (boutique : boosts et crédits), panneau ATELIER (améliorations), roue crantée (réglages).
const MODES := {"board": ["quests", "ach", "hats"], "recipes": ["recipes"], "shop": ["shop"], "workshop": ["upgrades"], "settings": ["sound"]}

var ui: GameUI
var tab := "quests"
var settings_mode := false
var mode := "board"
var scroll: ScrollContainer
var _drag_on := false
var _drag_moved := false
var _drag_y := 0.0
var _drag_v := 0.0
var tabs_grid: GridContainer
var tab_buttons := {}
var list_box: VBoxContainer
var title_label: Label


func _ready() -> void:
	var st := _box(CREAM, 34)
	st.border_color = ORANGE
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
	title_label = _label("Menu", 46, Color("c0503a"))
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title_label)
	top.add_child(_button("Fermer", Color("c0503a"), func() -> void: close(), 32, Vector2(170, 70)))
	var tabs := GridContainer.new()
	tabs_grid = tabs
	tabs.columns = 3
	tabs.add_theme_constant_override("h_separation", 8)
	tabs.add_theme_constant_override("v_separation", 8)
	vb.add_child(tabs)
	for t in TABS:
		var id: String = t[0]
		var b := _button(t[1], GREY, func() -> void: _tab_pressed(id), 26, Vector2(0, 62))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(b)
		tab_buttons[id] = b
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 100000   # le glissé est géré par _input (sinon double défilement)
	vb.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 12)
	fill_scroll(scroll, list_box)
	visible = false
	Cloud.changed.connect(func() -> void:
		if visible and tab == "sound":
			show_tab("sound"))


## Condition pour qu'un onglet apparaisse (une fois débloqué, il le reste dans tous les mondes).
static func tab_ready(id: String) -> bool:
	if id in ["recipes", "quests"]:
		return Game.tut >= 10
	if id == "hats" and Game.hats.size() > 1:
		return true
	return Levels.level() >= int(UNLOCK_LEVEL.get(id, 1))


static func tab_unlocked(id: String) -> bool:
	return id in Game.menus_seen


## Débloque les onglets qui viennent d'être atteints. Renvoie leurs noms (pour le petit message).
static func check_unlocks() -> Array:
	var out := []
	for t in TABS:
		var id: String = t[0]
		if not id in Game.menus_seen and tab_ready(id):
			Game.menus_seen.append(id)
			if Game.menus_migrate:
				continue
			Game.menus_new.append(id)
			out.append(t[1])
			if id == "shop":
				Game.menus_new.append("upgrades")
				out.append("Atelier")
	if Game.menus_migrate:
		Game.menus_migrate = false
		out.clear()
	if not out.is_empty():
		Game.save_meta()
	return out


static func any_unlocked() -> bool:
	return not Game.menus_seen.is_empty()


func _tab_pressed(id: String) -> void:
	if not tab_unlocked(id):
		var lv := int(UNLOCK_LEVEL.get(id, 0))
		ui.toast("Se débloque au niveau %d" % lv if lv > 0 else "Termine d'abord le tutoriel")
		return
	show_tab(id)


## Ouvert depuis le panneau-ardoise : on montre d'abord la nouveauté.
func open_board() -> void:
	var board: Array = MODES["board"]
	var first := ""
	for id in board:
		if id in Game.menus_new:
			first = id
			break
	if first == "" and (not tab in board or not tab_unlocked(tab)):
		for id in board:
			if tab_unlocked(id):
				first = id
				break
	if first == "":
		first = "quests"
	open(first)


## Roue crantée : seulement les réglages, sans les onglets.
func open_settings() -> void:
	settings_mode = true
	open("sound")


func open(which: String = "") -> void:
	if which != "":
		tab = which
	mode = "board"
	for m in MODES:
		if m != "board" and tab in MODES[m]:
			mode = m
	settings_mode = mode == "settings"
	tabs_grid.visible = mode == "board"
	scroll.scroll_vertical = 0
	visible = true
	pivot_offset = size / 2.0
	scale = Vector2.ONE * 0.85
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	show_tab(tab)


func close() -> void:
	visible = false
	settings_mode = false
	_cloud_confirm = false
	closed.emit()


func show_tab(id: String) -> void:
	tab = id
	if id in Game.menus_new:
		Game.menus_new.erase(id)
		Game.save_meta()
	for t in TABS:
		var k: String = t[0]
		var b: Button = tab_buttons[k]
		b.visible = k in MODES["board"]
		var open_ok := tab_unlocked(k)
		var c: Color = ORANGE if k == id else (GREY if open_ok else Color(GREY, 0.45))
		for s in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(s, _box(c, 20))
		if not open_ok:
			b.text = "Niv. %d" % int(UNLOCK_LEVEL[k]) if UNLOCK_LEVEL.has(k) else "?"
		else:
			b.text = String(t[1]) + ("  !" if k in Game.menus_new else "")
	for c in list_box.get_children():
		c.queue_free()
	match id:
		"quests":
			title_label.text = "Campagne  •  %d/%d" % [Campaign.chapters_done(), Campaign.CHAPTERS.size()]
			_fill_campaign()
			_fill_quests()
		"ach":
			title_label.text = "Succès %d/%d" % [Achievements.count_done(), Achievements.LIST.size()]
			_fill_ach()
		"shop":
			title_label.text = "Boutique"
			_fill_shop()
		"upgrades":
			title_label.text = "Atelier"
			_fill_upgrades()
		"sound":
			title_label.text = "Réglages"
			_fill_sound()
		"recipes":
			title_label.text = "Recettes  •  Niv. %d" % Levels.level()
			_fill_recipes()
		"licenses":
			title_label.text = "Licences"
			_fill_licenses()
		"hats":
			title_label.text = "Tenue"
			_fill_hats()


func _card(c: Color = Color(1, 1, 1, 0.7)) -> HBoxContainer:
	var p := PanelContainer.new()
	var st := _box(c, 22)
	st.content_margin_left = 18
	st.content_margin_right = 14
	st.content_margin_top = 14
	st.content_margin_bottom = 14
	p.add_theme_stylebox_override("panel", st)
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	list_box.add_child(p)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	p.add_child(hb)
	return hb


func _texts(hb: HBoxContainer, a: String, b: String, ca: Color = INK) -> VBoxContainer:
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(vb)
	var l1 := _label(a, 32, ca)
	l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(l1)
	var l2 := _label(b, 25, Color(INK, 0.75))
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(l2)
	return vb


func _bar(vb: VBoxContainer, f: float) -> void:
	var pb := ProgressBar.new()
	pb.min_value = 0.0
	pb.max_value = 1.0
	pb.value = f
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(0, 18)
	pb.add_theme_stylebox_override("background", _box(Color(0, 0, 0, 0.12), 9))
	pb.add_theme_stylebox_override("fill", _box(GREEN, 9))
	vb.add_child(pb)


func _fill_campaign() -> void:
	var cur := Campaign.current()
	for i in Campaign.CHAPTERS.size():
		var c: Dictionary = Campaign.CHAPTERS[i]
		var p := Campaign.chapter_progress(c)
		var done := p.x >= p.y
		var col := Color("fff1c4") if done else (Color(1, 1, 1, 0.85) if i == cur else Color(1, 1, 1, 0.45))
		var hb := _card(col)
		var vb := _texts(hb, "", "")
		var l1 := vb.get_child(0) as Label
		l1.text = "Chapitre %d : %s" % [i + 1, Campaign.chapter_name(i)]
		l1.add_theme_color_override("font_color", Color("c0503a") if done else INK)
		(vb.get_child(1) as Label).text = ("%d/%d" % [p.x, p.y]) + ("  •  " + WorldSkin.t(String(c["desc"])) if Game.world == "country" or i >= 5 else "")
		_bar(vb, float(p.x) / float(p.y))
		if i == cur:
			# L'histoire du chapitre en cours, et ses objectifs chiffrés
			var st := _label("", 23, Color("7a5a3a"))
			st.text = Campaign.story(i)
			st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			st.custom_minimum_size.x = 100
			vb.add_child(st)
			for g in c.get("goals", []):
				var ok := Campaign.goal_done(g)
				var gl := _label("", 24, GREEN if ok else INK)
				gl.text = ("✓  " if ok else "•  ") + WorldSkin.t(String(g[2])) + "  (%s / %s)" % [GameUI.fmt(min(Campaign.goal_value(g), int(g[1]))), GameUI.fmt(int(g[1]))]
				gl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				gl.custom_minimum_size.x = 100
				vb.add_child(gl)
		if done:
			hb.add_child(_label("✓", 46, GREEN))
	# Avant-goût du monde suivant : on sait dès le début ce qui nous attend
	var nxt := Game.next_world()
	if not Game.world_done():
		if nxt != "":
			var wn := String(Game.WORLD_NAMES[nxt])
			_section("✈  Prochain monde : %s — %s" % [wn.substr(0, 1).to_upper() + wn.substr(1), Game.WORLD_TAGS[nxt]], 26, Game.WORLD_INFO[nxt]["color"])
			_section("Au menu là-bas : %s. Finis les %d chapitres pour réveiller le portail (en haut à droite) !" % [Game.WORLD_INFO[nxt]["menu"], Campaign.CHAPTERS.size()], 22, INK)
		else:
			_section("D'autres mondes arrivent bientôt : le désert, l'Arctique, le Japon…" if Game.waiting_worlds() else "Dernier monde ! D'autres aventures arrivent bientôt…", 24, Color("6a3fd0"))
	if Game.world_done():
		_section("Campagne terminée ! Prépare ton voyage dans le portail magique :" if not Game.waiting_worlds() else "Campagne terminée, bravo chef ! Les prochains mondes arrivent bientôt.", 26, Color("6a3fd0"))
		var next := ""
		for w in Game.PORTAL_WORLDS:
			if Game.playable(w) and not w in Game.portals_open:
				next = w
				break
		if next != "":
			for ch in Campaign.trip_checks(next):
				_section(("✓  " if ch[1] else "•  ") + String(ch[0]) + ("" if ch[2] == "" else "  (" + String(ch[2]) + ")"), 24, GREEN if ch[1] else INK)


func _fill_quests() -> void:
	var intro := _label("Quêtes du jour (facultatives) : nouvelles chaque jour !", 26, Color("c0503a"))
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.custom_minimum_size.x = 100
	list_box.add_child(intro)
	for q in Quests.list():
		var hb := _card()
		var pr := Quests.progress(q)
		var vb := _texts(hb, q["text"], "%d / %d   •   +%s $" % [pr, q["goal"], GameUI.fmt(q["reward"])])
		_bar(vb, float(pr) / float(q["goal"]))
		if q["claimed"]:
			hb.add_child(_label("✓", 46, GREEN))
		elif Quests.ready(q):
			var qq: Dictionary = q
			hb.add_child(_button("Prendre", GREEN, func() -> void:
				var got := Quests.claim(qq)
				if got > 0:
					ui.toast("+%s $ !" % GameUI.fmt(got))
					Sfx.play("coin")
				show_tab("quests"), 30, Vector2(170, 80)))


func _fill_ach() -> void:
	for a in Achievements.LIST:
		var ok := Achievements.done(a)
		var secret: bool = a.get("secret", false)
		var hb := _card(Color("fff1c4") if ok else Color(1, 1, 1, 0.6))
		var reward := ""
		if a.has("money"):
			reward = "+%s $" % GameUI.fmt(a["money"])
		var title: String = ("★ " if ok else "") + (a["title"] if ok or not secret else "???")
		var desc: String = a["desc"] if ok or not secret else "Un secret se cache quelque part..."
		var vb := _texts(hb, title, desc + "   •   " + reward, Color("c0503a") if ok else INK)
		if not ok and not secret:
			_bar(vb, Achievements.progress(a))


func _section(t: String, size: int = 30, c: Color = Color("c0503a")) -> void:
	var l := _label(t, size, c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 100
	list_box.add_child(l)


func _fill_shop() -> void:
	# --- Boosts
	_section("Boosts  •  %d crédits" % Game.credits)
	var left := Monet.boost_left()
	if left > 0.0:
		_section("Boost en cours : ×%d encore %s" % [Monet.mult(), Monet.fmt_time(left)], 26, Color("6a3fd0"))
	for b in Monet.CREDIT_BOOSTS:
		var bb: Dictionary = b
		var hb := _card()
		_texts(hb, bb["title"], bb["desc"])
		var ok := Game.credits >= int(bb["cost"]) and Monet.can_boost(int(bb["mult"]), float(bb["secs"])) == ""
		hb.add_child(_shrink(_button("%d\ncrédits" % int(bb["cost"]), Color("7a5cff") if ok else GREY, func() -> void:
			var w := Monet.can_boost(int(bb["mult"]), float(bb["secs"]))
			if w != "":
				ui.toast(w)
			elif Monet.spend(int(bb["cost"])):
				Monet.start_boost(int(bb["mult"]), float(bb["secs"]))
				Sfx.play("ach")
				ui.toast("Boost ×%d activé !" % int(bb["mult"]))
			else:
				ui.toast("Pas assez de crédits !")
			show_tab("shop"), 24, Vector2(170, 86))))
	var hbc := _card()
	_texts(hbc, "Coup de pouce", "+%s $ tout de suite" % GameUI.fmt(Monet.cash_amount()))
	hbc.add_child(_shrink(_button("10\ncrédits", Color("7a5cff") if Game.credits >= 10 else GREY, func() -> void:
		if Monet.spend(10):
			Game.add_money(Monet.cash_amount())
			Sfx.play("coin")
		else:
			ui.toast("Pas assez de crédits !")
		show_tab("shop"), 24, Vector2(170, 86))))
	if Ads.enabled():
		var hbf := _card()
		_texts(hbf, "Crédits gratuits", "Regarde une pub : +%d crédits" % Monet.AD_CREDITS)
		hbf.add_child(_shrink(_button("VOIR\nLA PUB", Color("2fb8a8") if Monet.ads_left() > 0 else GREY, func() -> void:
			if Monet.ads_left() <= 0:
				ui.toast("Plus de pub aujourd'hui, reviens demain !")
				return
			if Ads.is_busy():
				ui.toast("Chargement de la pub…")
				return
			Ads.show_rewarded(func() -> void:
				Monet.add_credits(Monet.AD_CREDITS)
				Sfx.play("coin")
				ui.toast("+%d crédits !" % Monet.AD_CREDITS)
				if visible:
					show_tab("shop")), 26, Vector2(170, 86))))
	# Europe : la loi impose de pouvoir changer d'avis. Petit lien discret, seulement là où Google l'exige.
	if Ads.privacy_options_required():
		var link := LinkButton.new()
		link.text = "Choix des pubs"
		link.add_theme_font_size_override("font_size", Game.fs(22))
		link.add_theme_color_override("font_color", Color(INK, 0.6))
		link.custom_minimum_size.y = 48
		link.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		link.pressed.connect(Ads.show_privacy_options)
		list_box.add_child(link)
	# Les améliorations ont leur propre panneau, à côté du camion
	var hbu := _card()
	_texts(hbu, "Améliorations", "Elles sont au panneau ATELIER, près du portail")
	hbu.add_child(_shrink(_button("Y ALLER", ORANGE, func() -> void: open("upgrades"), 26, Vector2(170, 76))))


## Atelier : améliorations payées avec l'argent du monde.
func _fill_upgrades() -> void:
	_section("Améliorations  •  tu as %s $" % GameUI.fmt(Game.money))
	for it in Shop.LIST:
		if not Shop.visible(it):
			continue
		var hb := _card()
		var lvl := Shop.level(it["id"])
		_texts(hb, "%s  %s" % [it["title"], "●".repeat(lvl) + "○".repeat(Shop.MAX - lvl)], it["desc"])
		var p := Shop.price(it)
		if p < 0:
			hb.add_child(_label("MAX", 34, GREEN))
		else:
			var item: Dictionary = it
			var b := _button(GameUI.fmt(p) + " $", GREEN if Game.money >= p else GREY, func() -> void:
				if Shop.buy(item):
					Sfx.play("buy")
					bought.emit(item["id"])
				else:
					ui.toast("Pas assez d'argent !")
				show_tab("upgrades"), 30, Vector2(190, 80))
			hb.add_child(b)


func _fill_recipes() -> void:
	var pr := Levels.progress()
	_section("XP : %d / %d avant le niveau %d   •   Tu as %s $" % [pr[0], pr[1], Levels.level() + 1, GameUI.fmt(Game.money)], 24, Color(INK, 0.7))
	for r in Recipes.LIST:
		var id: String = r["id"]
		var owned := Levels.recipe_unlocked(id)
		var hb := _card(Color("fff1c4") if owned else Color(1, 1, 1, 0.7))
		var names: PackedStringArray = []
		for t in r["items"]:
			names.append(String(Recipes.NAMES.get(t, t)))
		var desc := ", ".join(names) + "   •   vendu %d $" % int(r["price"])
		if not Recipes.ingredients_open(r):
			desc += "   •   il manque une machine"
		_texts(hb, r["name"], desc)
		var b: Button
		if owned:
			b = _button("AU MENU", ORANGE, func() -> void: pass, 24, Vector2(170, 76))
		elif Levels.level_ok(id):
			var price: int = Levels.RECIPE_PRICE[id]
			b = _button("ACHETER\n%s $" % GameUI.fmt(price), GREEN if Game.money >= price else GREY, func() -> void:
				if Levels.buy(id):
					Sfx.play("buy")
					ui.toast("Nouvelle recette au menu !")
				else:
					ui.toast("Pas assez d'argent !")
				show_tab("recipes"), 24, Vector2(170, 86))
		else:
			b = _button("NIVEAU %d" % int(Levels.RECIPE_LEVEL[id]), GREY, func() -> void: ui.toast("Sers des clients pour gagner de l'XP !"), 24, Vector2(170, 76))
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(b)


func _shrink(b: Button) -> Button:
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return b


func _fill_hats() -> void:
	var found := 0
	for h in Hats.LIST:
		if Hats.owned(String(h["id"])):
			found += 1
	_section("Chapeaux trouvés : %d / %d" % [found, Hats.LIST.size()], 26, Color(INK, 0.7))
	for h in Hats.LIST:
		var id: String = h["id"]
		var mine := Hats.owned(id)
		if not mine:
			# Pas encore trouvé : on garde la surprise (nom caché), avec juste un indice
			var hl := _card(Color(0.85, 0.82, 0.78, 0.6))
			_texts_raw(hl, "Chapeau secret  ???", h["hint"])
			var lk := _button("À TROUVER", GREY, func() -> void: ui.toast(String(h["hint"])), 22, Vector2(170, 76))
			lk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			hl.add_child(lk)
			continue
		var hb := _card(Color(1.0, 0.93, 0.75, 0.9) if Game.hat == id else Color(1, 1, 1, 0.7))
		_texts_raw(hb, h["name"], "Chapeau secret trouvé !" if id != "toque" else h["hint"])
		var b: Button
		if Game.hat == id:
			b = _button("PORTÉ", ORANGE, func() -> void: pass, 26, Vector2(170, 76))
		else:
			b = _button("METTRE", GREEN, func() -> void:
				Game.hat = id
				Game.save_meta()
				Sfx.play("pop")
				hat_changed.emit()
				show_tab("hats"), 26, Vector2(170, 76))
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(b)


## Comme _texts, sans traduction par monde (noms de chapeaux et de mondes).
func _texts_raw(hb: HBoxContainer, a: String, b: String) -> void:
	var vb := _texts(hb, "", "")
	(vb.get_child(0) as Label).text = a
	(vb.get_child(1) as Label).text = b


var _cloud_confirm := false


## Compte Google : envoyer / récupérer la partie (Play Jeux).
func _fill_account() -> void:
	# Sans le service Play Jeux (module non activé dans cette version) : pas de section du tout,
	# plutôt qu'une option qui ne marche pas.
	if not Cloud.available():
		return
	_section("Sauvegarde Google")
	var hb := _card()
	if not Cloud.signed_in:
		_texts(hb, "Compte Google", "Connecte-toi pour garder ta partie en cas de changement de téléphone." + ("\n" + Cloud.status if Cloud.status != "" else ""))
		hb.add_child(_shrink(_button("CONNEXION", GREEN, func() -> void:
			Cloud.sign_in(), 24, Vector2(170, 76))))
		return
	_texts(hb, "Envoyer ma partie", Cloud.status if Cloud.status != "" else "Copie tous tes mondes dans ton compte Google")
	hb.add_child(_shrink(_button("ENVOYER", GREEN, func() -> void:
		Cloud.upload(), 24, Vector2(170, 76))))
	var hb2 := _card()
	_texts(hb2, "Récupérer ma partie", "Remplace la partie de ce téléphone par celle du compte" if not _cloud_confirm else "Sûr ? La partie de ce téléphone sera remplacée")
	hb2.add_child(_shrink(_button("CONFIRMER" if _cloud_confirm else "RÉCUPÉRER", Color("c0503a") if _cloud_confirm else ORANGE, func() -> void:
		if _cloud_confirm:
			_cloud_confirm = false
			Cloud.download()
		else:
			_cloud_confirm = true
			show_tab("sound"), 24, Vector2(170, 76))))


func _fill_sound() -> void:
	# Langue : tout le jeu change tout de suite
	var hl := _card()
	_texts(hl, "Langue / Language", "Français ou English")
	hl.add_child(_shrink(_button("FRANÇAIS" if Lang.current() == "fr" else "ENGLISH", ORANGE, func() -> void:
		Game.lang = "en" if Lang.current() == "fr" else "fr"
		Game.save_meta()
		Lang.apply()
		Sfx.play("pop")
		show_tab("sound"), 26, Vector2(190, 76))))
	_section("Son")
	_volume_card("Musique", "La petite musique du monde", Game.music_vol, func(v: float) -> void:
		Game.music_vol = v
		sound_changed.emit())
	_volume_card("Bruitages", "Machines, four, pièces, boutons...", Game.sfx_vol, func(v: float) -> void:
		Game.sfx_vol = v
		sound_changed.emit()
		Sfx.play("coin", -3.0))
	_volume_card("Environnement", "Oiseaux, vagues, vent, animaux...", Game.env_vol, func(v: float) -> void:
		Game.env_vol = v
		sound_changed.emit()
		Sfx.play(WorldSkin.env_sound(), -4.0))
	_fill_account()
	_section("Affichage")
	var hq := _card()
	var qnames := {"auto": "AUTO", "high": "BEAUX", "low": "ÉCO"}
	var qdesc := "Auto : s'adapte au téléphone" + (" (économie activée)" if Game.quality_auto_low else "")
	if Game.quality == "high":
		qdesc = "Ombres et contours lissés"
	elif Game.quality == "low":
		qdesc = "Plus fluide sur les vieux téléphones, économise la batterie"
	_texts(hq, "Graphismes", qdesc)
	hq.add_child(_shrink(_button(qnames[Game.quality], ORANGE, func() -> void:
		Game.quality = {"auto": "high", "high": "low", "low": "auto"}[Game.quality]
		Game.save_meta()
		Game.apply_quality(get_tree())
		show_tab("sound"), 28, Vector2(150, 76))))
	var ht := _card()
	_texts(ht, "Taille du texte", "Un peu plus petit, pour mieux voir la carte" if Game.small_text else "Taille normale")
	ht.add_child(_shrink(_button("PETIT" if Game.small_text else "NORMAL", ORANGE, func() -> void:
		Game.set_small_text(not Game.small_text)
		Sfx.play("pop")
		show_tab("sound"), 28, Vector2(150, 76))))
	var hd := _card()
	_texts(hd, "Cycle jour / soir", "Matin, journée, coucher de soleil et soirée (24 min). Jamais de nuit noire.")
	hd.add_child(_shrink(_button("OUI" if Game.day_cycle else "NON", GREEN if Game.day_cycle else GREY, func() -> void:
		Game.day_cycle = not Game.day_cycle
		Game.save_meta()
		show_tab("sound"), 28, Vector2(150, 76))))
	var hs := _card()
	var sinfo := Seasons.current()
	var sdesc := "Décor de saison et de fêtes selon la date (Noël, Halloween...)"
	if Game.seasons_on and str(sinfo["event"]) != "":
		sdesc = "En ce moment : " + {"christmas": "Noël", "halloween": "Halloween", "newyear": "Nouvel An"}.get(sinfo["event"], "fête") + " !"
	_texts(hs, "Thèmes de saison", sdesc)
	hs.add_child(_shrink(_button("OUI" if Game.seasons_on else "NON", GREEN if Game.seasons_on else GREY, func() -> void:
		Game.seasons_on = not Game.seasons_on
		Game.save_meta()
		Game.save_game()
		get_tree().reload_current_scene(), 28, Vector2(150, 76))))
	if Dev.cheats():
		Dev.fill_menu(self)
	_fill_legal()


func _fill_legal() -> void:
	_section("Confidentialité")
	if Monet.PRIVACY_URL != "":
		var hb := _card()
		_texts(hb, "Politique de confidentialité", "Ce que le jeu fait de tes données")
		hb.add_child(_shrink(_button("LIRE", GREY, func() -> void:
			OS.shell_open(Monet.PRIVACY_URL), 26, Vector2(150, 76))))
	_section("Crédits")
	_texts(_card(), "Développement", "Amgt et Claude.ia")
	_texts(_card(), "Le mot du créateur", "\n\n".join(CREATOR_NOTE))
	_texts(_card(), "Modèles 3D", "Modèles du jeu : Claude.ia\nPersonnages : Kay Lousberg (CC0)\nDécors de fêtes et nature : Kenney (CC0)")
	var hl := _card()
	_texts(hl, "Licences", "Moteur, modules et icônes utilisés par le jeu")
	hl.add_child(_shrink(_button("LIRE", GREY, func() -> void:
		scroll.scroll_vertical = 0
		show_tab("licenses"), 26, Vector2(150, 76))))
	list_box.add_child(_label("Version %s" % ProjectSettings.get_setting("application/config/version", ""), 22, Color(INK, 0.5)))


## Textes de licence obligatoires (MIT, Apache...). Godot fournit lui-même les siens et ceux de ses composants.
func _fill_licenses() -> void:
	list_box.add_child(_shrink(_button("RETOUR", ORANGE, func() -> void:
		scroll.scroll_vertical = 0
		show_tab("sound"), 26, Vector2(190, 76))))
	var infos: Dictionary = Engine.get_license_info()
	var mit: String = infos["Expat"]
	_license("Godot Engine", Engine.get_license_text())
	_license("Godot AdMob Plugin", "Copyright (c) 2020-present Poing Studios\n\n" + mit)
	_license("Godot Play Game Services", "Copyright (c) 2023 Jacob Ibáñez Sánchez\n\n" + mit)
	_license("Material Symbols", "Copyright Google LLC\n\n" + String(infos["Apache-2.0"]))
	var parts := PackedStringArray()
	for c: Dictionary in Engine.get_copyright_info():
		var who := PackedStringArray()
		for p: Dictionary in c["parts"]:
			who.append("© " + "\n© ".join(p["copyright"]) + "\n" + String(p["license"]))
		parts.append(String(c["name"]) + "\n" + "\n".join(who))
	_license("Godot : third-party components", "\n\n".join(parts))
	for k: String in infos:
		if k != "Apache-2.0":
			_license(k, infos[k])


func _license(t: String, body: String) -> void:
	_section(t, 26)
	var l := Label.new()
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.text = body
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", Game.fs(18))
	l.add_theme_color_override("font_color", INK)
	list_box.add_child(l)


func _volume_card(title: String, desc: String, value: float, cb: Callable) -> void:
	var hb := _card()
	var vb := _texts(hb, title, desc)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	vb.add_child(row)
	var pct := _label("%d %%" % int(round(value * 100)), 28, INK)
	pct.custom_minimum_size = Vector2(90, 0)
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.1
	sl.value = value
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.custom_minimum_size = Vector2(0, 64)
	var grab := _box(ORANGE, 24)
	grab.content_margin_left = 22
	grab.content_margin_right = 22
	sl.add_theme_stylebox_override("slider", _box(Color("e0953c", 0.28), 10))
	sl.add_theme_stylebox_override("grabber_area", _box(GREEN, 10))
	sl.add_theme_stylebox_override("grabber_area_highlight", _box(GREEN, 10))
	var icon := _dot_texture()
	sl.add_theme_icon_override("grabber", icon)
	sl.add_theme_icon_override("grabber_highlight", icon)
	sl.value_changed.connect(func(v: float) -> void:
		pct.text = "%d %%" % int(round(v * 100))
		cb.call(v))
	row.add_child(sl)
	row.add_child(pct)


func _dot_texture() -> Texture2D:
	var img := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	for y in 48:
		for x in 48:
			var d := Vector2(x - 23.5, y - 23.5).length()
			if d < 22.0:
				img.set_pixel(x, y, Color("e0953c") if d > 16.0 else Color.WHITE)
	return ImageTexture.create_from_image(img)


## Barre de défilement des fenêtres : fine, arrondie, aux couleurs du jeu, avec un petit espace à côté des cartes.
static func fill_scroll(sc: ScrollContainer, content: Control) -> void:
	var bar := func(c: Color, long: float) -> StyleBoxFlat:
		var s := StyleBoxFlat.new()
		s.bg_color = c
		s.set_corner_radius_all(5)
		s.content_margin_left = 5
		s.content_margin_right = 5
		s.content_margin_top = long
		s.content_margin_bottom = long
		return s
	var vs := sc.get_v_scroll_bar()
	vs.add_theme_stylebox_override("scroll", bar.call(Color("e0953c", 0.18), 4.0))
	vs.add_theme_stylebox_override("scroll_focus", StyleBoxEmpty.new())
	vs.add_theme_stylebox_override("grabber", bar.call(Color("e0a860"), 30.0))
	vs.add_theme_stylebox_override("grabber_highlight", bar.call(Color("e0953c"), 30.0))
	vs.add_theme_stylebox_override("grabber_pressed", bar.call(Color("c97f28"), 30.0))
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.add_child(content)
	sc.add_child(m)
	# L'espace n'existe que si la barre est là (liste plus longue que la fenêtre)
	var fit := func() -> void: m.add_theme_constant_override("margin_right", 12 if vs.visible else 0)
	vs.visibility_changed.connect(fit)
	fit.call()


func _box(c: Color, r: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s


func _label(t: String, size: int, c: Color) -> Label:
	var l := Label.new()
	l.text = WorldSkin.t(t)
	l.add_theme_font_size_override("font_size", Game.fs(size))
	l.add_theme_color_override("font_color", c)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


func _button(t: String, c: Color, cb: Callable, size: int, min_size: Vector2) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", Game.fs(size))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, Color.WHITE)
	b.add_theme_stylebox_override("normal", _box(c, 20))
	b.add_theme_stylebox_override("hover", _box(c, 20))
	b.add_theme_stylebox_override("pressed", _box(c.darkened(0.15), 20))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	# Un glissé pour faire défiler la liste ne doit pas appuyer sur le bouton en dessous
	b.pressed.connect(func() -> void:
		if not _drag_moved:
			cb.call())
	return b


# ------------------------------------------------------------------ défilement au doigt
## On fait défiler en glissant n'importe où sur la liste (cartes, textes, boutons), avec un peu d'élan.
func _input(event: InputEvent) -> void:
	if not visible or scroll == null:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			_drag_on = scroll.get_global_rect().has_point(mb.position)
			_drag_moved = false
			_drag_y = mb.position.y
			_drag_v = 0.0
		else:
			_drag_on = false
			# _drag_moved reste vrai jusqu'au prochain appui : le bouton relâché n'agit pas
	elif event is InputEventMouseMotion and _drag_on:
		var mm := event as InputEventMouseMotion
		var dy := mm.position.y - _drag_y
		if not _drag_moved and absf(dy) > 14.0:
			_drag_moved = true
			_drag_y = mm.position.y
			dy = 0.0
		if _drag_moved:
			_drag_y = mm.position.y
			scroll.scroll_vertical -= int(round(dy))
			_drag_v = lerpf(_drag_v, -dy / maxf(get_process_delta_time(), 0.008), 0.5)


func _process(delta: float) -> void:
	if not visible or _drag_on or absf(_drag_v) < 30.0:
		return
	scroll.scroll_vertical += int(round(_drag_v * delta))
	_drag_v *= exp(-5.0 * delta)
