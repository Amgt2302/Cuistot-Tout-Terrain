class_name Shop
extends RefCounted
## Boutique du menu : petits bonus achetables, 3 fois maximum chacun.

const MAX := 3

const LIST := [
	{"id": "cow_plus", "title": "Vache en plus", "desc": "Une vache de plus dans l'enclos", "prices": [600, 1500, 3500], "req": ""},
	{"id": "bag_plus", "title": "Sac plus grand", "desc": "+2 places dans le sac du chef", "prices": [900, 2500, 6000], "req": ""},
	{"id": "barnum_plus", "title": "Barnum plus grand", "desc": "+4 places par ingrédient sous le barnum (8 → 20)", "prices": [1500, 6000, 24000], "req": ""},
	{"id": "speed", "title": "Baskets du chef", "desc": "Le chef court 8 % plus vite", "prices": [1200, 3000, 7000], "req": ""},
	{"id": "walkway", "title": "Passerelles du potager", "desc": "Des planches dans le potager : on y court 15 % plus vite", "prices": [1000, 2500, 5000], "req": "z_garden"},
	{"id": "shroom_plus", "title": "Coin à champignons", "desc": "4 touffes de champignons en plus", "prices": [1500, 3000, 6000], "req": "z_forest"},
	{"id": "goat_plus", "title": "Chèvre en plus", "desc": "Une chèvre de plus dans l'enclos", "prices": [2500, 5000, 9000], "req": "z_goats"},
]


static func level(id: String) -> int:
	return Game.shop_level(id)


static func price(it: Dictionary) -> int:
	var l := level(it["id"])
	return -1 if l >= MAX else int(it["prices"][l])


static func visible(it: Dictionary) -> bool:
	return it["req"] == "" or Game.has(it["req"])


static func buy(it: Dictionary) -> bool:
	var p := price(it)
	if p < 0 or Game.money < p or not visible(it):
		return false
	Game.add_money(-p)
	Game.shop[it["id"]] = level(it["id"]) + 1
	Game.save_game()
	return true
