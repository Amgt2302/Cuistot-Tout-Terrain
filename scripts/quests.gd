class_name Quests
extends RefCounted
## Quêtes du jour : 3 petits objectifs, renouvelés chaque jour, pour gagner un peu d'argent.


static func today() -> String:
	return Time.get_date_string_from_system()


## Récompense qui suit la progression (plus on a débloqué, plus ça rapporte).
static func reward_scale() -> int:
	var n := 0
	for k in Game.unlocks:
		if not String(k).begins_with("ach_"):
			n += 1
	return int(round((80.0 + n * 55.0) / 10.0)) * 10


static func _pool() -> Array:
	var p := [
		{"stat": "served", "n": 15, "text": "Servir %d burgers"},
		{"stat": "cow_tap", "n": 20, "text": "Tapoter %d fois les vaches"},
		{"stat": "made_bread", "n": 12, "text": "Cuire %d pains"},
		{"stat": "made_steak", "n": 12, "text": "Griller %d steaks"},
	]
	if Game.has("z_garden"):
		p.append({"stat": "made_salad", "n": 10, "text": "Couper %d salades"})
		p.append({"stat": "made_tomato_slice", "n": 10, "text": "Couper %d tomates"})
	if Game.has("potatoes"):
		p.append({"stat": "made_fries", "n": 10, "text": "Frire %d cornets de frites"})
	if Game.has("z_forest"):
		p.append({"stat": "picked_mushroom", "n": 20, "text": "Ramasser %d champignons"})
		p.append({"stat": "red_mushroom", "n": 5, "text": "Éclater %d gros champignons"})
	if Game.has("z_goats"):
		p.append({"stat": "milk", "n": 10, "text": "Traire %d briques de lait"})
	if Game.has("z_lake"):
		p.append({"stat": "caught_fish", "n": 6, "text": "Pêcher %d poissons"})
	for r in Recipes.available():
		if r["id"] != "classic":
			p.append({"stat": "served_" + r["id"], "n": 5, "text": "Servir %d × " + r["name"]})
	if Game.has("ach_vip"):
		p.append({"stat": "served_vip", "n": 2, "text": "Servir %d clients VIP"})
	return p


## Crée les quêtes du jour si besoin.
static func refresh() -> void:
	if Game.quests.get("day", "") == today() and Game.quests.has("list"):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(today())
	var pool := _pool()
	var list := []
	var reward := reward_scale()
	while list.size() < 3 and not pool.is_empty():
		var q: Dictionary = pool.pop_at(rng.randi() % pool.size())
		list.append({"stat": q["stat"], "goal": q["n"], "text": q["text"] % q["n"],
			"base": Game.stat(q["stat"]), "reward": reward * (1 + list.size()), "claimed": false})
	Game.quests = {"day": today(), "list": list}


static func list() -> Array:
	refresh()
	return Game.quests["list"]


static func progress(q: Dictionary) -> int:
	return min(Game.stat(q["stat"]) - int(q["base"]), int(q["goal"]))


static func ready(q: Dictionary) -> bool:
	return not q["claimed"] and progress(q) >= int(q["goal"])


static func claim(q: Dictionary) -> int:
	if not ready(q):
		return 0
	q["claimed"] = true
	Game.add_money(int(q["reward"]))
	Game.add_stat("quests_done")
	Levels.add_xp(25)
	return int(q["reward"])


static func count_ready() -> int:
	var n := 0
	for q in list():
		if ready(q):
			n += 1
	return n
