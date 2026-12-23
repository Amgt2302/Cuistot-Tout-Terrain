class_name Achievements
extends RefCounted
## Succès : ils rapportent un peu d'argent (les recettes, elles, se débloquent avec les niveaux). "secret" = caché tant qu'on ne l'a pas trouvé.

const LIST := [
	# --- Succès de production
	{"id": "green", "title": "Main verte", "desc": "Couper 8 salades", "stat": "made_salad", "goal": 8, "money": 150},
	{"id": "tomato", "title": "Rouge tomate", "desc": "Couper 12 tomates", "stat": "made_tomato_slice", "goal": 12, "money": 250},
	{"id": "fries", "title": "Patate chaude", "desc": "Frire 10 cornets de frites", "stat": "made_fries", "goal": 10, "money": 300},
	{"id": "picker", "title": "Cueilleur", "desc": "Ramasser 25 champignons", "stat": "picked_mushroom", "goal": 25, "money": 400},
	{"id": "cheesy", "title": "Petit fromager", "desc": "Faire 10 fromages", "stat": "made_cheese", "goal": 10, "money": 500},
	{"id": "regular", "title": "Les habitués", "desc": "Servir 120 burgers", "stat": "served", "goal": 120, "money": 800},
	{"id": "fisher", "title": "Pêcheur du dimanche", "desc": "Pêcher 10 poissons", "stat": "caught_fish", "goal": 10, "money": 600},
	{"id": "vip", "title": "Service 5 étoiles", "desc": "Servir 5 clients VIP", "stat": "served_vip", "goal": 5, "money": 1200},
	# --- Succès pour le plaisir
	{"id": "first", "title": "Premier client", "desc": "Servir un burger", "stat": "served", "goal": 1, "money": 20},
	{"id": "fifty", "title": "Ça tourne !", "desc": "Servir 50 burgers", "stat": "served", "goal": 50, "money": 300},
	{"id": "star", "title": "Burger star", "desc": "Servir 500 burgers", "stat": "served", "goal": 500, "money": 4000},
	{"id": "moo", "title": "Ami des vaches", "desc": "Tapoter 100 fois les vaches", "stat": "cow_tap", "goal": 100, "money": 200},
	{"id": "boom", "title": "Boum champignon", "desc": "Éclater 15 gros champignons rouges", "stat": "red_mushroom", "goal": 15, "money": 500},
	{"id": "milk", "title": "Traite express", "desc": "Traire 30 briques de lait", "stat": "milk", "goal": 30, "money": 600},
	{"id": "piggy", "title": "Tirelire", "desc": "Gagner 10 000 $ au total", "stat": "earned", "goal": 10000, "money": 800},
	{"id": "tycoon", "title": "Magnat du burger", "desc": "Gagner 200 000 $ au total", "stat": "earned", "goal": 200000, "money": 10000},
	{"id": "walker", "title": "Marathonien", "desc": "Marcher 2 km", "stat": "walked", "goal": 2000, "money": 500},
	{"id": "quests", "title": "Assidu", "desc": "Finir 6 quêtes du jour", "stat": "quests_done", "goal": 6, "money": 1000},
	{"id": "oops", "title": "Oups...", "desc": "Laisser partir un client VIP", "stat": "vip_lost", "goal": 1, "money": 50},
	{"id": "rupture", "title": "Rupture de stock", "desc": "Un client se rabat sur un Classique", "stat": "downgrade", "goal": 1, "money": 30},
	{"id": "gnome", "title": "Gnome farceur", "desc": "Trouver le gnome caché et le tapoter 5 fois", "stat": "gnome", "goal": 1, "money": 800, "secret": true},
	{"id": "duck", "title": "Coin coin !", "desc": "Faire copain avec le canard du lac", "stat": "duck", "goal": 1, "money": 800, "secret": true},
]


static func done(a: Dictionary) -> bool:
	return Game.has("ach_" + a["id"])


static func progress(a: Dictionary) -> float:
	return clamp(float(Game.stat(a["stat"])) / float(a["goal"]), 0.0, 1.0)


## Renvoie les succès qui viennent d'être obtenus (et les marque).
static func check() -> Array:
	var out := []
	for a in LIST:
		if not done(a) and Game.stat(a["stat"]) >= int(a["goal"]):
			Game.unlocks["ach_" + a["id"]] = true
			if a.has("money"):
				Game.add_money(int(a["money"]))
			out.append(a)
	return out


static func count_done() -> int:
	var n := 0
	for a in LIST:
		if done(a):
			n += 1
	return n
