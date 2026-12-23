class_name Levels
extends RefCounted
## Niveaux du chef (un par monde) : l'XP vient des clients servis, des achats et des quêtes.
## Chaque niveau est un peu plus dur à atteindre. Un niveau rend une recette disponible,
## qu'on achète ensuite pour une petite somme (MENU > Recettes). Les quêtes ne donnent jamais de recette.

## Niveau requis pour chaque recette.
const RECIPE_LEVEL := {"classic": 1, "garden": 2, "tomato": 3, "menu": 4, "forest": 5, "cheese": 6, "fish": 7, "mountain": 8, "chef": 10}
## Prix d'achat (léger) de chaque recette.
const RECIPE_PRICE := {"classic": 0, "garden": 150, "tomato": 300, "menu": 450, "forest": 650, "cheese": 900, "fish": 1500, "mountain": 2500, "chef": 5000}
## Anciennes parties : la recette était donnée par un succès (elles la gardent, voir migrate).
const LEGACY := {"garden": "green", "tomato": "tomato", "menu": "fries", "forest": "picker", "cheese": "cheesy", "mountain": "regular", "fish": "fisher", "chef": "vip"}


## XP pour passer du niveau l au niveau l + 1 (15, 40, 80, 120, 170, 220, 280, 340, 405...).
static func need(l: int) -> int:
	return int(round(15.0 * pow(float(l), 1.5) / 5.0)) * 5


## Rythme du jeu : un délai qui part de « start » au niveau 1 et raccourcit jusqu'à « end » au niveau 20 (puis ne bouge plus).
const PACE_MAX_LV := 20
static var _lv_cache := 1
static var _lv_frame := -1


static func pace(start: float, end: float) -> float:
	var f := Engine.get_process_frames()
	if f != _lv_frame:
		_lv_frame = f
		_lv_cache = level()
	var k: float = clamp(float(_lv_cache - 1) / float(PACE_MAX_LV - 1), 0.0, 1.0)
	return lerp(start, end, k)


static func xp() -> int:
	return Game.stat("xp")


static func level() -> int:
	var l := 1
	var left := xp()
	while left >= need(l):
		left -= need(l)
		l += 1
	return l


## Progression dans le niveau courant : [xp dans le niveau, xp nécessaire].
static func progress() -> Array:
	var l := 1
	var left := xp()
	while left >= need(l):
		left -= need(l)
		l += 1
	return [left, need(l)]


static func add_xp(v: int) -> void:
	Game.add_stat("xp", max(1, v))


static func recipe_unlocked(id: String) -> bool:
	return id == "classic" or Game.has("rec_" + id)


## Partie d'avant la correction : les recettes déjà offertes par un succès restent acquises.
static func migrate(unlocks: Dictionary) -> void:
	for id: String in LEGACY:
		if unlocks.has("ach_" + String(LEGACY[id])):
			unlocks["rec_" + id] = true


static func level_ok(id: String) -> bool:
	return level() >= int(RECIPE_LEVEL.get(id, 1))


static func buyable(id: String) -> bool:
	return not recipe_unlocked(id) and level_ok(id)


static func buy(id: String) -> bool:
	var price: int = RECIPE_PRICE.get(id, 0)
	if not buyable(id) or Game.money < price:
		return false
	Game.money -= price
	Game.unlocks["rec_" + id] = true
	Game.save_game()
	return true


## Recettes qu'on peut acheter maintenant (pour la pastille du menu).
static func count_buyable() -> int:
	var n := 0
	for r in Recipes.LIST:
		if buyable(r["id"]) and Recipes.ingredients_open(r):
			n += 1
	return n
