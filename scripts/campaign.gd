class_name Campaign
extends RefCounted
## Campagne d'un monde : 10 chapitres racontés comme une petite histoire, puis la préparation du voyage.
## Un chapitre se termine en achetant ses zones jaunes (pads) et/ou en remplissant ses objectifs (goals).
## Facultatif : chapeaux, quêtes du jour, succès, boutique (chemins…), boosts.

const CHAPTERS := [
	{"title": "Le food truck", "desc": "Grill, moulin, premiers employés", "pads": ["bag", "grill2", "grill3", "auto_mill", "employee", "cashier"]},
	{"title": "Le potager", "desc": "Légumes, patates et arrosage", "pads": ["z_garden", "garden2", "auto_water", "robot_cut", "bag2", "potatoes", "auto_grill"]},
	{"title": "La forêt", "desc": "Champignons, récolte auto et livreur", "pads": ["z_forest", "forest2", "auto_harvest", "runner", "auto_forest"]},
	{"title": "Les chèvres", "desc": "Lait, fromagerie, éleveur et frigos", "pads": ["z_goats", "rancher", "reserve", "auto_milk", "fast_cheese", "ads"]},
	{"title": "Le lac", "desc": "Pêche, filet et 2e livreur", "pads": ["z_lake", "pro_rod", "auto_fish", "runner2"]},
	{"title": "Le grand menu", "desc": "Toutes les recettes à la carte (niveau 10)", "recipes": true},
	{"title": "La terrasse", "desc": "Terrasse, guirlandes et sac de 16 places", "pads": ["terrace", "lights", "bag3"]},
	{"title": "La renommée", "desc": "Clients fidèles et VIP ravis", "goals": [["served", 250, "Servir 250 clients"], ["served_vip", 10, "Ravir 10 clients VIP"], ["level", 15, "Atteindre le niveau 15"]]},
	{"title": "Le festival", "desc": "Grand Chef et grand final", "goals": [["served_chef", 25, "Servir 25 fois « Le Grand Chef »"], ["level", 15, "Atteindre le niveau 15"]]},
	{"title": "Le grand voyage", "desc": "Préparer le départ vers le prochain monde", "goals": [["served", 650, "Servir 650 clients"], ["level", 20, "Atteindre le niveau 20"]]},
]

## Noms des chapitres dans chaque monde (même structure, décor différent).
const NAMES := {
	"country": ["Le food truck", "Le potager", "La forêt", "Les chèvres", "Le lac", "Le grand menu", "La terrasse", "La renommée", "La fête du village", "Le grand départ"],
	"beach": ["Le bar de plage", "Le verger", "La jungle", "Les vaches", "Le lagon", "La grande carte", "La paillote", "Les vacanciers", "La fête de la plage", "Cap sur le désert"],
	"desert": ["Le taco truck", "Le potager", "Le canyon", "Les chèvres", "L'oasis", "Le grand festin", "Le patio", "La légende du désert", "La fiesta", "Cap sur le grand Nord"],
	"arctic": ["Le glacier", "La serre", "La pinède", "Les chèvres des neiges", "La banquise", "La grande carte", "Le chalet", "Les explorateurs", "La fête des lumières", "Cap sur le Japon"],
	"japan": ["Le ramen truck", "Le potager", "La bambouseraie", "Les chèvres", "L'étang aux carpes", "La grande carte", "La terrasse de thé", "Le maître ramen", "Le festival des lanternes", "Cap sur l'Italie"],
	"city": ["Le pizza truck", "Le potager du toit", "Le parc", "Les chèvres urbaines", "Le canal", "La grande carte", "La terrasse", "La star du quartier", "La fête de la piazza", "La légende du chef"],
}

## Petite histoire : une phrase par chapitre, montrée au début du chapitre.
const STORY := {
	"country": [
		"Mamie Josette t'a légué son vieux food truck. « Fais-le revivre, mon petit ! » Les gens du village ont faim…",
		"Le maire passe goûter : « Il manque de la verdure ! » Il t'offre un bout de terrain pour un potager.",
		"Un vieux bûcheron raconte que les meilleurs champignons poussent dans la forêt voisine. On y va ?",
		"La fermière d'à côté part à la retraite et te confie ses chèvres. Fromage maison en vue !",
		"Le pêcheur du lac a entendu parler de toi. « Mes poissons dans tes burgers ? Marché conclu ! »",
		"Le journal local veut une photo de ta carte complète. Débloque toutes les recettes !",
		"Les clients veulent rester manger sur place. Une terrasse, des guirlandes… le camion devient un vrai resto !",
		"On parle de toi jusqu'à la ville. Des clients importants arrivent : régale-les tous !",
		"Le village organise une grande fête en ton honneur. Une fanfare jouera sur la place. Dernier coup de feu, chef !",
		"Une carte postale arrive : « Bar de plage cherche chef, les pieds dans le sable ! » Le vieux portail en haut à droite se réveille… Prépare le voyage !",
	],
	"beach": [
		"Bienvenue sur l'île ! Le vieux bar de plage de Tonton Kiki cherche un nouveau barman.",
		"Les vacanciers réclament des fruits frais. Un verger t'attend derrière les dunes.",
		"Kiki murmure qu'un cacao rare pousse au cœur de la jungle…",
		"Un fermier de l'île te prête ses vaches : chantilly maison pour tous !",
		"Le lagon cache des coquillages magnifiques. Les enfants en raffolent en bonbons !",
		"Une influenceuse arrive demain : il faut la carte complète !",
		"Une paillote les pieds dans le sable, des guirlandes au coucher du soleil… le rêve.",
		"Les bateaux de croisière s'arrêtent exprès pour ton bar. Ravis-les tous !",
		"La fête de la plage commence ! Un groupe joue sur la plage jusqu'au bout de la nuit.",
		"Un cowboy en tongs te parle d'un taco truck perdu au milieu des cactus. Le portail magique chauffe déjà : prépare tes valises !",
	],
	"desert": [
		"La caravane t'a déposé au bord d'une route brûlante. Abuela Rosa te prête sa plancha : « ¡Vamos! »",
		"Rosa te montre un coin d'ombre où les avocats poussent bien. Guacamole en vue !",
		"Dans le canyon poussent les piments les plus forts du monde… attention aux larmes !",
		"Les chèvres du ranch voisin donnent un lait parfait pour le fromage fondu.",
		"Une oasis cachée ! Les poissons y sont délicieux en tacos.",
		"Le grand concours de tacos approche : il te faut toutes les recettes.",
		"Un patio avec des lampions pour manger à l'ombre : les cowboys adorent.",
		"On raconte ta légende de saloon en saloon. Les VIP du désert débarquent !",
		"¡Fiesta! Mariachis sur la place, piñatas et tacos à volonté. C'est ta fête, chef !",
		"Un ours polaire t'écrit : « Ici, on mange des glaces même en hiver ! » Le portail souffle un vent froid… Le grand Nord t'attend.",
	],
	"arctic": [
		"Brrr ! Le vieux glacier d'Olaf est gelé depuis des années. Tu vas le réchauffer… avec des glaces !",
		"Une serre bien chaude pour faire pousser des fruits rouges au milieu de la neige.",
		"Les écureuils de la pinède partagent leurs pommes de pin. Pignons croquants !",
		"Les chèvres des neiges donnent une crème si douce… parfaite pour la chantilly.",
		"Sous la banquise, les poissons font des biscuits rigolos. Les pingouins adorent !",
		"Les explorateurs veulent goûter toute ta carte avant leur expédition.",
		"Un chalet en bois, des guirlandes sous les aurores… le glacier le plus cosy du monde.",
		"Des explorateurs du monde entier viennent te voir. Ne les fais pas attendre dans le froid !",
		"La fête des lumières illumine la banquise. Un orchestre joue sous les aurores. Bravo chef !",
		"Un message arrive sur un pétale de cerisier : un ramen truck t'attend au pied du mont Fuji. Le portail sent le bouillon !",
	],
	"japan": [
		"Sous les cerisiers, Maître Hiro te confie sa petite cuisine ambulante. « Le secret, c'est la patience. »",
		"Hiro te montre comment faire pousser chou et radis dans un potager bien rangé.",
		"Dans la bambouseraie poussent des shiitakés parfumés. Chut… écoute le vent dans les bambous.",
		"Une fermière te confie ses chèvres. Son tofu au lait est une spécialité du village !",
		"L'étang aux carpes est rempli de poissons. Les sashimis seront parfaits.",
		"Hiro veut goûter toute ta carte avant de te donner son tablier.",
		"Une terrasse de thé avec des lanternes : on y mange en regardant les pétales tomber.",
		"Les guides gastronomiques parlent de toi. Deviens le maître ramen du village !",
		"Le festival des lanternes illumine la nuit. Taiko sur la place, et toi aux fourneaux !",
		"Nonna Lucia t'invite sur sa piazza : « Ma pizza a besoin de toi, chef ! » Le portail s'ouvre sur la ville…",
	],
	"city": [
		"Une petite place en ville, des passants pressés… Nonna Lucia te prête son four : « Mamma mia, au travail ! »",
		"Sur les toits, Lucia cultive basilic et tomates. Elle te montre son potager secret.",
		"Le parc de la ville cache des champignons délicieux sous ses grands arbres.",
		"Des chèvres en ville ? Oui ! Leur mozzarella est la meilleure du quartier.",
		"Les pêcheurs du canal te vendent leurs anchois. Pizza napolitaine en vue !",
		"Un critique gastronomique viendra goûter toute ta carte. Prépare-toi !",
		"Une terrasse sur la piazza, des guirlandes entre les lampadaires : la dolce vita !",
		"Les stars de la ville font la queue devant ton camion. Ne les déçois pas !",
		"La fête de la piazza ! Un orchestre sur la place, des danseurs partout. Bellissimo, chef !",
		"Six mondes, six camions : tu es une légende ! Le portail brille pour toujours. Et chut… d'autres mondes arrivent bientôt.",
	],
}


static func chapter_name(i: int) -> String:
	return String(NAMES.get(Game.world, NAMES["country"])[i])


static func story(i: int) -> String:
	var s: Array = STORY.get(Game.world, STORY["country"])
	return String(s[i]) if i >= 0 and i < s.size() else ""


## Préparation du voyage : quelques niveaux de plus après la fin, puis le prix du billet.
const PREP_LEVEL := 20


static func goal_value(g: Array) -> int:
	if String(g[0]) == "level":
		return Levels.level()
	return Game.stat(String(g[0]))


static func goal_done(g: Array) -> bool:
	return goal_value(g) >= int(g[1])


static func chapter_progress(c: Dictionary) -> Vector2i:
	if c.get("recipes", false):
		var n := 0
		for r in Recipes.LIST:
			if Levels.recipe_unlocked(String(r["id"])):
				n += 1
		return Vector2i(n, Recipes.LIST.size())
	var done := 0
	var total := 0
	for id in c.get("pads", []):
		total += 1
		if Game.has(id):
			done += 1
	for g in c.get("goals", []):
		total += 1
		if goal_done(g):
			done += 1
	return Vector2i(done, total)


static func chapter_done(c: Dictionary) -> bool:
	var p := chapter_progress(c)
	return p.x >= p.y


static func chapters_done() -> int:
	var n := 0
	for c in CHAPTERS:
		if chapter_done(c):
			n += 1
	return n


## Chapitre en cours (le premier pas fini), ou -1 si tout est fini.
static func current() -> int:
	for i in CHAPTERS.size():
		if not chapter_done(CHAPTERS[i]):
			return i
	return -1


static func complete() -> bool:
	return current() == -1


## Conditions pour ouvrir le monde w : [texte, rempli ?, détail].
static func trip_checks(w: String) -> Array:
	var lv := Levels.level()
	var pr := Levels.progress()
	var price: int = Game.WORLD_PRICES.get(w, 0)
	return [
		["Terminer la campagne de ce monde (%d/%d chapitres)" % [chapters_done(), CHAPTERS.size()], Game.world_done(), ""],
		["Atteindre le niveau %d" % PREP_LEVEL, lv >= PREP_LEVEL, "" if lv >= PREP_LEVEL else "Niv. %d  •  XP %d/%d" % [lv, pr[0], pr[1]]],
		["Réunir %s $ pour le voyage" % GameUI.fmt(price), Game.money >= price, "" if Game.money >= price else "il manque %s $" % GameUI.fmt(price - Game.money)],
	]


static func can_open(w: String) -> bool:
	for c in trip_checks(w):
		if not c[1]:
			return false
	return true
