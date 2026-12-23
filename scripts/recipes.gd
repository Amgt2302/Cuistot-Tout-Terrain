class_name Recipes
extends RefCounted
## Recettes de la campagne : plus on ouvre de zones, plus les commandes sont complètes (et chères).

const INGREDIENTS := ["bread", "steak", "salad", "tomato_slice", "mushroom_slice", "cheese", "fish_fried", "fries"]

const NAMES := {
	"bread": "Pain", "steak": "Steak", "salad": "Salade", "tomato_slice": "Tomate",
	"mushroom_slice": "Champi", "cheese": "Fromage", "fish_fried": "Poisson", "fries": "Frites",
}

## Zone qui produit chaque ingrédient ("" = dès le début)
const SOURCE := {
	"bread": "", "steak": "", "salad": "z_garden", "tomato_slice": "z_garden",
	"mushroom_slice": "z_forest", "cheese": "z_goats", "fish_fried": "z_lake", "fries": "potatoes",
}

const LIST := [
	{"id": "classic", "name": "Classique", "items": ["bread", "steak"], "price": 10},
	{"id": "garden", "name": "Burger Jardin", "items": ["bread", "steak", "salad"], "price": 18},
	{"id": "tomato", "name": "Burger Tomate", "items": ["bread", "steak", "salad", "tomato_slice"], "price": 26},
	{"id": "menu", "name": "Menu Frites", "items": ["bread", "steak", "fries"], "price": 28},
	{"id": "forest", "name": "Le Forestier", "items": ["bread", "steak", "mushroom_slice", "salad"], "price": 32},
	{"id": "cheese", "name": "Cheeseburger", "items": ["bread", "steak", "cheese"], "price": 30},
	{"id": "mountain", "name": "Le Montagnard", "items": ["bread", "steak", "cheese", "mushroom_slice", "tomato_slice", "salad"], "price": 65},
	{"id": "fish", "name": "Fish Burger", "items": ["bread", "fish_fried", "cheese", "salad"], "price": 55},
	{"id": "chef", "name": "Le Grand Chef", "items": ["bread", "steak", "fish_fried", "cheese", "tomato_slice", "salad", "mushroom_slice", "fries"], "price": 130},
]


## Plage : 3 parfums de smoothie (« fries » = ananas) et des morceaux d'ananas en supplément.
const BEACH_MORE := ["fries_banana", "fries_straw", "potato_cut"]
const FLAVORS := ["fries", "fries_banana", "fries_straw"]
const TOPPINGS := ["potato_cut", "salad", "tomato_slice"]
const TOPPING_PRICE := 8


## Ingrédients rangés au barnum dans ce monde.
static func ingredients() -> Array:
	return INGREDIENTS + BEACH_MORE if WorldSkin.beach() else INGREDIENTS


static func label_of(t: String) -> String:
	if WorldSkin.beach():
		match t:
			"fries":
				return "Smoothie ananas"
			"fries_banana":
				return "Smoothie banane"
			"fries_straw":
				return "Smoothie fraise"
			"potato_cut":
				return "Ananas"
	return NAMES[t]


## Commande d'un client. À la Plage, il veut un parfum précis, et une fois sur deux des morceaux de fruit en plus.
static func order_from(r: Dictionary) -> Dictionary:
	if not WorldSkin.beach() or not r["items"].has("fries"):
		return r
	var o := r.duplicate(true)
	o["items"][o["items"].find("fries")] = FLAVORS.pick_random()
	if o["id"] == "menu" and randf() < 0.5:
		o["items"].append(TOPPINGS.pick_random())
		o["price"] = int(o["price"]) + TOPPING_PRICE
		o["extra"] = true
	return o


static func ingredient_open(t: String) -> bool:
	var z: String = SOURCE.get(t, "potatoes")
	return z == "" or Game.has(z)


static func ingredients_open(r: Dictionary) -> bool:
	for t in r["items"]:
		if not ingredient_open(t):
			return false
	return true


## La machine ne suffit pas : il faut aussi avoir débloqué la recette (niveau + achat).
static func is_available(r: Dictionary) -> bool:
	return Levels.recipe_unlocked(r["id"]) and ingredients_open(r)


static func available() -> Array:
	var out := []
	for r in LIST:
		if is_available(r):
			out.append(r)
	return out


static func classic() -> Dictionary:
	return LIST[0]


## Tirage pondéré : les recettes les plus récentes (et complètes) sortent plus souvent.
static func pick() -> Dictionary:
	var av := available()
	var total := 0
	for i in av.size():
		total += 1 + i * 2
	var r := randi() % total
	for i in av.size():
		r -= 1 + i * 2
		if r < 0:
			return av[i]
	return av[0]


static func open_ingredients() -> Array:
	var out := []
	for t in ingredients():
		if ingredient_open(t):
			out.append(t)
	return out
