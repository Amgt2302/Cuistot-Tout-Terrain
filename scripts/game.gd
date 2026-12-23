extends Node
## Etat global du jeu : argent, déblocages, tutoriel, sauvegarde et gains hors ligne.

signal money_changed(value: int)
signal unlocked(id: String)
signal offline_ready

var meta_path := "user://meta.json"
var save_paths := {"country": "user://save.json", "beach": "user://save_beach.json", "desert": "user://save_desert.json", "arctic": "user://save_arctic.json", "japan": "user://save_japan.json", "city": "user://save_city.json"}
const WORLDS := ["country", "beach", "desert", "arctic", "japan", "city"]
const WORLD_NAMES := {"country": "la Campagne", "beach": "la Plage", "desert": "le Désert", "arctic": "l'Arctique", "japan": "le Japon", "city": "la Ville"}
const OFFLINE_MAX := 7200.0      # 2 h réelles max
const OFFLINE_RATE := 0.05       # $ par seconde et par employé (rendement réduit)

var money: int = 0
var unlocks: Dictionary = {}
var pad_paid: Dictionary = {}
var tut: int = 0
var stats: Dictionary = {}      # compteurs pour les succès et les quêtes
var paid: Dictionary = {}       # employé -> heure (unix) jusqu'à laquelle son travail est payé
var shop: Dictionary = {}       # niveau acheté de chaque article de la boutique
var quests: Dictionary = {}     # {"day": "2026-12-12", "list": [...]}
var world: String = "country"
var worlds_done: Array = []
## Mondes ouverts avec le portail (payés une fois, ouverts pour toujours).
var portals_open: Array = ["country"]
var hats: Array = ["toque"]
var show_fps: bool = false
var day_cycle: bool = true          # matin / jour / coucher de soleil / soirée
var season_force := ""             # tests / triche : forcer une saison ou une fête
var seasons_on: bool = false        # décor de saison et de fêtes (suit la date du téléphone)
# Monétisation (commune à tous les mondes)
var credits: int = 0
var boost_mult: int = 1
var boost_secs: float = 0.0
var install_id: String = ""
var quality: String = "auto"   # auto / high / low
var quality_auto_low := false
## Onglets du panneau-menu déjà débloqués (communs à tous les mondes) et ceux pas encore ouverts (« ! »).
var menus_seen: Array = []
var menus_new: Array = []
var menus_migrate := false
var ads_day: String = ""
## Langue : "" = celle du téléphone, sinon "fr" ou "en".
var lang: String = ""
var ads_count: int = 0
## Test de performance : tout débloqué, rien n'est sauvegardé, la vraie partie revient à la fin.
var perf_mode: bool = false
## Texte un peu plus petit (réglages > Affichage).
var small_text: bool = false
const SMALL_TEXT := 0.9


## Taille de police selon le réglage du joueur.
func fs(size: int) -> int:
	return int(round(size * SMALL_TEXT)) if small_text else size


## Change la taille de tous les textes déjà à l'écran, sans relancer la partie.
func set_small_text(on: bool) -> void:
	if on == small_text:
		return
	small_text = on
	save_meta()
	var k := SMALL_TEXT if on else 1.0 / SMALL_TEXT
	for n in get_tree().root.find_children("*", "", true, false):
		if n is Label3D:
			n.font_size = int(round(n.font_size * k))
		elif n is Control and n.has_theme_font_size_override("font_size"):
			n.add_theme_font_size_override("font_size", int(round(n.get_theme_font_size("font_size") * k)))
var hat: String = "toque"
## Prix d'ouverture d'un nouveau monde (payé avec l'argent du monde où l'on est).
const WORLD_PRICES := {"beach": 60000, "desert": 150000, "arctic": 300000, "japan": 500000, "city": 800000}
## Tous les mondes du portail, dans l'ordre d'affichage. Ceux absents de WORLDS arrivent bientôt.
const PORTAL_WORLDS := ["country", "beach", "desert", "arctic", "japan", "city"]
## Présentation des mondes dans le portail.
const WORLD_INFO := {
	"country": {"color": Color("6cc04a"), "desc": "La campagne où tout commence : ton premier food truck de burgers.", "mech": "Vaches, grill, moulin, potager, forêt, chèvres et pêche", "menu": "Burgers, salades, frites, fromage et poisson pané"},
	"beach": {"color": Color("2fb8c8"), "desc": "Un bar de plage sous les palmiers, les pieds dans le sable.", "mech": "Cocotiers à secouer, shaker à cocktails, givreur de verres, lagon", "menu": "Coco Loco, Banana Coco, Tropical Fraise… 9 cocktails"},
	"desert": {"color": Color("e0953c"), "desc": "Un taco truck au milieu des cactus et des canyons.", "mech": "Poules, plancha, comal à tortillas, oasis et cactus", "menu": "Tacos, nachos, burritos… 9 recettes épicées"},
	"arctic": {"color": Color("6aa8e8"), "desc": "Un glacier sur la banquise, sous les aurores boréales.", "mech": "Rennes, sorbetière à manivelle, gaufrier, pêche sous la glace", "menu": "Cornets, chocolat chaud, L'Avalanche… 9 glaces"},
	"japan": {"color": Color("e8789a"), "desc": "Un ramen truck sous les cerisiers en fleurs, face au mont Fuji.", "mech": "Poules, grill à yakitori, rizière, bambous, étang aux carpes", "menu": "Donburi, ramens, tempuras, Sushi Party… 9 plats japonais"},
	"city": {"color": Color("2f9a5a"), "desc": "Un pizza truck sur une piazza italienne, entre fontaine et campanile.", "mech": "Cochons, pétrin, basilic sur les toits, parc et canal", "menu": "Margherita, Quatre Saisons, Napolitaine… 9 pizzas"},
}
const WORLD_TAGS := {"country": "Le food truck de la ferme", "beach": "Bar de plage sous les palmiers", "desert": "Taco truck au pays des cactus", "arctic": "Glacier sur la banquise", "japan": "Ramen truck sous les cerisiers", "city": "Pizza truck sur la piazza"}
## Barres de volume : le volume RESSENTI (0,5 = deux fois moins fort à l'oreille). Voir Sfx.vol_db().
var music_vol: float = 1.0
var sfx_vol: float = 1.0
var env_vol: float = 1.0     # la map : ambiance et animaux (les machines suivent sfx_vol)
var music_on: bool:
	get:
		return music_vol > 0.01
var sfx_on: bool:
	get:
		return sfx_vol > 0.01
var env_on: bool:
	get:
		return env_vol > 0.01

var offline_seconds: float = 0.0
var offline_gain: int = 0
var employees_asleep: bool = false

var _save_t: float = 0.0
var _last_time: float = 0.0


func _ready() -> void:
	# Les tests utilisent leurs propres fichiers : ils n'effacent jamais la vraie partie
	if "--autotest" in OS.get_cmdline_user_args():
		meta_path = "user://test_meta.json"
		for k in save_paths:
			save_paths[k] = String(save_paths[k]).replace("user://", "user://test_")
	_load_meta()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lang="):
			lang = a.substr(7)
	Lang.apply()
	if install_id == "":
		install_id = "%08x%08x" % [randi(), randi()]
	# Lancement direct dans un monde (aperçu sur PC) : -- --beach ou -- --country
	var args := OS.get_cmdline_user_args()
	for a in args:
		# Aperçu d'un monde précis (tests de vue) : --world=beach
		if a.begins_with("--world=") and a.substr(8) in WORLDS:
			world = a.substr(8)
	if not "--autotest" in args:
		if "--beach" in args:
			world = "beach"
		elif "--desert" in args:
			world = "desert"
		elif "--arctic" in args:
			world = "arctic"
		elif "--japan" in args:
			world = "japan"
		elif "--city" in args:
			world = "city"
		elif "--country" in args:
			world = "country"
	load_game()
	if "--perf" in args:
		start_perf()


# ------------------------------------------------------------------ fichiers
## Écriture sûre : fichier temporaire puis renommage (une coupure pendant l'écriture ne casse jamais la partie),
## l'ancienne version est gardée en .bak, et une empreinte détecte les modifications à la main.
const _SALT := "CHANGE_ME"


func _write_json(path: String, data: Dictionary) -> void:
	var text := JSON.stringify(data)
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("Sauvegarde impossible : " + path)
		return
	f.store_string(text + "\n#" + (text + _SALT).sha256_text())
	f.close()
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"):
			DirAccess.remove_absolute(path + ".bak")
		DirAccess.rename_absolute(path, path + ".bak")
	DirAccess.rename_absolute(tmp, path)


## Lit une sauvegarde : {} si absente ou illisible (on essaie alors la copie .bak).
## La clé "_tampered" signale une empreinte fausse (fichier modifié à la main).
func _read_json(path: String) -> Dictionary:
	for p in [path, path + ".bak"]:
		if not FileAccess.file_exists(p):
			continue
		var raw := FileAccess.get_file_as_string(p)
		var text := raw
		var hash := ""
		var cut := raw.rfind("\n#")
		if cut >= 0:
			text = raw.substr(0, cut)
			hash = raw.substr(cut + 2).strip_edges()
		var d: Variant = JSON.parse_string(text)
		if typeof(d) != TYPE_DICTIONARY:
			continue
		# Anciennes sauvegardes sans empreinte : acceptées telles quelles
		if hash != "" and hash != (text + _SALT).sha256_text():
			d["_tampered"] = true
		return d
	return {}


func _load_meta() -> void:
	var d := _read_json(meta_path)
	if d.is_empty():
		return
	world = String(d.get("world", "country"))
	if not save_paths.has(world) or not playable(world):
		world = "country"     # la partie de l'autre monde reste enregistrée
	worlds_done = d.get("done", [])
	portals_open = d.get("portals", ["country"])
	hats = d.get("hats", ["toque"])
	hat = String(d.get("hat", "toque"))
	show_fps = bool(d.get("fps", false))
	day_cycle = bool(d.get("day_cycle", true))
	seasons_on = bool(d.get("seasons", false))
	credits = int(d.get("credits", 0))
	boost_mult = int(d.get("boost_mult", 1))
	boost_secs = clampf(float(d.get("boost_secs", 0.0)), 0.0, Monet.MAX_BOOST_SECS)
	ads_day = String(d.get("ads_day", ""))
	lang = String(d.get("lang", ""))
	small_text = bool(d.get("small_text", false))
	ads_count = int(d.get("ads_count", 0))
	install_id = String(d.get("install_id", ""))
	quality = String(d.get("quality", "auto"))
	quality_auto_low = bool(d.get("quality_auto_low", false))
	# Ancienne partie (avant le panneau-menu) : ce qui est déjà atteint s'ouvre sans « ! »
	menus_migrate = not d.has("menus_seen")
	menus_seen = d.get("menus_seen", [])
	menus_new = d.get("menus_new", [])
	if d.get("_tampered", false):
		# Fichier modifié à la main : on garde la progression, mais pas les crédits ni le boost
		credits = 0
		boost_secs = 0.0
	if not world in portals_open:
		portals_open.append(world)
	music_vol = float(d.get("music_vol", 1.0))
	sfx_vol = float(d.get("sfx_vol", 1.0))
	env_vol = float(d.get("env_vol", 1.0))
	if int(d.get("vol_v", 1)) < 2:
		# Anciennes barres (puissance brute) : même volume entendu, arrondi à la dizaine
		music_vol = _old_volume(float(d.get("music_vol", 0.8)))
		sfx_vol = _old_volume(sfx_vol)
		env_vol = _old_volume(env_vol)
	if int(d.get("vol_v", 1)) < 3:
		# Tous les sons sont maintenant au même niveau : les 3 barres repartent à 100 % (un son coupé reste coupé)
		music_vol = 1.0 if music_vol > 0.01 else 0.0
		sfx_vol = 1.0 if sfx_vol > 0.01 else 0.0
		env_vol = 1.0 if env_vol > 0.01 else 0.0


func _old_volume(v: float) -> float:
	return 0.0 if v <= 0.01 else clampf(snappedf(pow(v, 0.6), 0.1), 0.1, 1.0)


func save_meta() -> void:
	if perf_mode:
		return
	_write_json(meta_path, ({"world": world, "done": worlds_done, "portals": portals_open, "hats": hats, "hat": hat, "fps": show_fps, "day_cycle": day_cycle, "seasons": seasons_on, "credits": credits, "boost_mult": boost_mult, "boost_secs": boost_secs, "ads_day": ads_day, "ads_count": ads_count, "install_id": install_id, "quality": quality, "quality_auto_low": quality_auto_low, "lang": lang, "small_text": small_text, "music_vol": music_vol, "sfx_vol": sfx_vol, "env_vol": env_vol, "vol_v": 3, "menus_seen": menus_seen, "menus_new": menus_new}))


func is_beach() -> bool:
	return world == "beach"


func next_world() -> String:
	var i := WORLDS.find(world)
	return WORLDS[i + 1] if i >= 0 and i + 1 < WORLDS.size() and playable(WORLDS[i + 1]) else ""


## Passe dans un autre monde : sauvegarde celui-ci, charge l'autre (argent, déblocages... propres à chaque monde).
func start_perf() -> void:
	save_game()
	perf_mode = true
	reset_save()
	money = 5000000
	tut = 999
	unlocks["welcome"] = true
	for it in Shop.LIST:
		shop[it["id"]] = Shop.MAX
	offline_gain = 0
	employees_asleep = false


func end_perf() -> void:
	perf_mode = false
	reset_save()
	load_game()
	offline_gain = 0
	employees_asleep = false


## Mondes jouables dans la version publique (Play Store). Les autres sont affichés « BIENTÔT ».
## La version de dev les garde tous ouverts ; « --public » permet d'y tester la version publique.
const PUBLIC_WORLDS := ["country", "beach"]


func playable(w: String) -> bool:
	if not w in WORLDS:
		return false
	if OS.is_debug_build() and not "--public" in OS.get_cmdline_user_args():
		return true
	return w in PUBLIC_WORLDS


## Tout ce qui est jouable est déjà ouvert, et d'autres mondes sont encore « BIENTÔT ».
func waiting_worlds() -> bool:
	var closed := false
	for w in WORLDS:
		if not playable(w):
			closed = true
		elif w != world and not w in portals_open:
			return false
	return closed


## Y a-t-il encore un monde à ouvrir (ou déjà ouvert) à part celui-ci ?
func other_worlds() -> bool:
	for w in WORLDS:
		if w != world and playable(w):
			return true
	return false


func world_done() -> bool:
	return world in worlds_done


## Le portail apparaît quand le monde est terminé, ou si un autre monde est déjà ouvert (pour revenir).
func portal_visible() -> bool:
	return world_done() or portals_open.size() > 1


## Ouvre un nouveau monde : il faut avoir fini celui-ci et payer le prix.
func open_world(w: String) -> bool:
	# Toutes les conditions (campagne finie, niveau de préparation, prix) sont revérifiées ici
	if w in portals_open or not playable(w) or not Campaign.can_open(w):
		return false
	var price: int = WORLD_PRICES.get(w, 0)
	money -= price
	portals_open.append(w)
	save_meta()
	save_game()
	return true


func switch_world(w: String) -> void:
	save_game()
	world = w
	money = 0
	unlocks = {}
	pad_paid = {}
	tut = 0
	stats = {}
	paid = {}
	shop = {}
	quests = {}
	load_game()
	offline_gain = 0
	employees_asleep = false
	save_meta()
	save_game()


func _process(delta: float) -> void:
	Monet.tick(delta)
	_save_t += delta
	if _save_t > 5.0:
		_save_t = 0.0
		save_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		save_game()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		if _last_time > 0.0:
			_compute_offline(_last_time)
			if offline_gain > 0 or employees_asleep:
				offline_ready.emit()


func low_quality() -> bool:
	return quality == "low" or (quality == "auto" and quality_auto_low)


## Graphismes « économie » pour les vieux téléphones : pas d'ombres, pas d'anticrénelage, rendu à 80 %.
func apply_quality(tree: SceneTree) -> void:
	var low := low_quality()
	var vp := tree.root
	vp.msaa_3d = Viewport.MSAA_DISABLED if low else Viewport.MSAA_2X
	vp.scaling_3d_scale = 0.8 if low else 1.0
	for l in tree.get_nodes_in_group("sun"):
		(l as DirectionalLight3D).shadow_enabled = not low


func has(id: String) -> bool:
	return bool(unlocks.get(id, false))


func unlock(id: String) -> void:
	unlocks[id] = true
	unlocked.emit(id)
	save_game()


func add_money(v: int) -> void:
	money += v
	if v > 0:
		add_stat("earned", v)
	money_changed.emit(money)


func stat(id: String) -> int:
	return int(stats.get(id, 0))


func add_stat(id: String, n: int = 1) -> void:
	stats[id] = stat(id) + n


func shop_level(id: String) -> int:
	return int(shop.get(id, 0))


func capacity() -> int:
	var base := 4
	if has("bag3"):
		base = 16
	elif has("bag2"):
		base = 12
	elif has("bag"):
		base = 8
	return base + 2 * shop_level("bag_plus")


func zones_open() -> int:
	var n := 0
	for z in ["z_garden", "z_forest", "z_goats", "z_lake"]:
		if has(z):
			n += 1
	return n


func save_game() -> void:
	if perf_mode:
		return
	_last_time = Time.get_unix_time_from_system()
	var data := {
		"money": money,
		"unlocks": unlocks,
		"pad_paid": pad_paid,
		"tut": tut,
		"stats": stats,
		"shop": shop,
		"quests": quests,
		"paid": paid,
		"rec_v": 2,
		"time": _last_time,
	}
	_write_json(save_paths[world], data)
	save_meta()


func load_game() -> void:
	var data := _read_json(save_paths[world])
	if data.is_empty():
		return
	money = int(data.get("money", 0))
	unlocks = data.get("unlocks", {})
	if int(data.get("rec_v", 1)) < 2:
		Levels.migrate(unlocks)
	pad_paid = data.get("pad_paid", {})
	tut = int(data.get("tut", 0))
	stats = data.get("stats", {})
	shop = data.get("shop", {})
	quests = data.get("quests", {})
	paid = data.get("paid", {})
	_compute_offline(float(data.get("time", Time.get_unix_time_from_system())))


func reset_save() -> void:
	money = 0
	unlocks = {}
	pad_paid = {}
	tut = 0
	stats = {}
	paid = {}
	shop = {}
	quests = {}
	save_game()


func _compute_offline(last: float) -> void:
	var elapsed := Time.get_unix_time_from_system() - last
	offline_seconds = elapsed
	offline_gain = 0
	employees_asleep = false
	if elapsed < 60.0 or not has("employee"):
		return
	# L'équipe ne travaille que pendant le temps payé (1 h par salaire)
	var worked: float = clamp(float(paid.get("employee", last + 3600.0)) - last, 0.0, min(elapsed, OFFLINE_MAX))
	offline_gain = int(worked * OFFLINE_RATE * (1 + 2 * zones_open()))
	money += offline_gain
	money_changed.emit(money)
