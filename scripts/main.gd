extends Node3D
## Scène principale : construit le monde et fait tourner la boucle de jeu.

const PICK_R := 1.15
const TAP_RANGE := 5.0
## Marge autour du grill pour le doigt (pixels du jeu, écran large de 720).
const GRILL_TAP_MARGIN := 22.0
## Sur le grill, un appui reste un appui même si le doigt glisse un peu (pixels) ou traîne (secondes).
const GRILL_TAP_SLIDE := 40.0
const GRILL_TAP_TIME := 0.7
const CAM_OFFSET := Vector3(0, 10.5, 9.0)
const CAM_OFFSET_TRUCK := Vector3(0, 9.0, 3.2)
const BOUNDS := Rect2(-28.0, -19.5, 56.0, 38.0)
const QUEUE_START := Vector3(1.0, 0, -8.8)
const CUSTOMER_SPAWN := Vector3(24, 0, -8.4)
const CUSTOMER_EXIT := Vector3(24, 0, -9.8)

const TUT := [
	["Tape 2 fois une vache pour obtenir un steak", "pick_raw_steak"],
	["Pose le steak cru sur le grill", "dep_raw_steak"],
	["Tape le grill pour retourner le steak", "flip"],
	["Ramasse le steak cuit", "pick_steak"],
	["Récolte le blé en marchant dessus", "harvest"],
	["Pose le blé au moulin et tape 5 fois", "flour"],
	["Ramasse la farine et mets-la au four", "dep_flour"],
	["Pose pain + steak sous le barnum derrière le camion (PRÉPA)", "dep_bread"],
	["Entre dans le camion et va à la fenêtre (SERVICE) pour servir", "served"],
	["Arrête-toi sur un rond jaune ou tape-le pour l'acheter", "unlock"],
	["Tape le panneau-ardoise : campagne et succès. Recettes = affiche MENU du camion", "board"],
]
## Message de bienvenue, une seule fois par monde.
const WELCOME := {
	"beach": ["Bienvenue à la plage !", "Ici, ton camion devient un BAR À COCKTAILS !\n\nSecoue les cocotiers, frappe la coco au shaker, givre les verres au sucre de canne...\n\nLe portail magique devant le camion te ramène dans tes autres mondes quand tu veux."],
	"arctic": ["Bienvenue dans l'Arctique !", "Ici, ton camion devient un GLACIER !\n\nTape les rennes pour la crème, tourne la manivelle de la sorbetière, fais des cornets au gaufrier...\n\nLe portail magique devant le camion te ramène dans tes autres mondes quand tu veux."],
	"japan": ["Bienvenue au Japon !", "Ici, ton camion devient un RAMEN TRUCK !\n\nTape les poules pour les yakitoris, pile le riz, fais tes bols au cuiseur...\n\nLe portail magique devant le camion te ramène dans tes autres mondes quand tu veux."],
	"city": ["Bienvenue en ville !", "Ici, ton camion devient un PIZZA TRUCK !\n\nTape les cochons pour le jambon, pétris la pâte, ajoute basilic et mozzarella...\n\nLe portail magique devant le camion te ramène dans tes autres mondes quand tu veux."],
	"desert": ["Bienvenue dans le désert !", "Ici, ton camion vend des TACOS !\n\nTape les poules, grille le poulet à la plancha, fais des tortillas au four...\n\nLe portail magique devant le camion te ramène dans tes autres mondes quand tu veux."],
}
const BOARD_POS := Vector3(-3.6, 0, -8.6)
## Panneau ATELIER (améliorations), à côté du portail, au bord du chemin (tous les mondes).
const WORKSHOP_POS := Vector3(15.3, 0, -12.7)
const WORKSHOP_TUT := "Nouveau : l'ATELIER ! Suis la flèche près du portail et tape le panneau pour améliorer ton sac, ta vitesse..."

## Emplacements des ronds : UN par machine ou par zone. Toutes les améliorations d'une même chose se suivent
## au même endroit : quand l'une est achetée, la suivante prend sa place.
const PAD_SPOTS := {
	"bag": Vector3(-2.6, 0, -0.4),     # le sac
	"grill": Vector3(-7.75, 0, -5.8),     # collé au grill
	"mill": Vector3(12.1, 0, -5.3),     # collé au moulin
	"board": Vector3(0.6, 0, -5.8),     # collé à la planche, à droite
	"commis": Vector3(4.6, 0, 1.6),     # devant le champ
	"sales": Vector3(5.2, 0, -11.2),     # porte du camion : vendeur, puis panneau pub
	"deliver": Vector3(5.0, 0, -13.9),     # à côté du barnum : les 2 livreurs
	"cows": Vector3(-5.2, 0, 0.3),     # entrée de l'enclos, là où arrive la cagette à steaks
	"garden": Vector3(1.5, 0, 7.8),     # entrée du potager
	"forest": Vector3(-15.2, 0, 7.0),     # entrée de la forêt
	"goats": Vector3(8.2, 0, 7.6),     # entrée des chèvres
	"cheese": Vector3(6.2, 0, 11.5),     # collé à la fromagerie
	"lake": Vector3(15.2, 0, 5.2),     # entrée du lac
	"fridge": Vector3(3.8, 0, -19.3),     # à côté des frigos
	"truck": Vector3(-1.2, 0, -7.6),     # devant le camion
	"terrace": Festival.CENTER,
}
## Ronds visibles en même temps : le joueur a toujours le choix, sans être noyé.
const PADS_MAX := 3
## Dans l'ordre d'apparition. « req » : ce qu'il faut VRAIMENT avoir avant (la planche n'existe pas sans le potager…).
var pad_defs := [
	{"id": "bag", "title": "GRAND SAC", "price": 30, "pos": PAD_SPOTS["bag"], "req": ""},
	{"id": "grill2", "title": "GRILL\n2 PLACES", "price": 60, "pos": PAD_SPOTS["grill"], "req": ""},
	{"id": "auto_mill", "title": "MOULIN\nAUTO", "price": 120, "pos": PAD_SPOTS["mill"], "req": ""},
	{"id": "grill3", "title": "GRILL\n3 PLACES", "price": 180, "pos": PAD_SPOTS["grill"], "req": "grill2"},
	{"id": "employee", "title": "EMBAUCHER\nUN COMMIS", "price": 150, "pos": PAD_SPOTS["commis"], "req": ""},
	{"id": "cashier", "title": "EMBAUCHER\nUN VENDEUR", "price": 200, "pos": PAD_SPOTS["sales"], "req": ""},
	{"id": "z_garden", "title": "OUVRIR\nLE POTAGER", "price": 350, "pos": PAD_SPOTS["garden"], "req": ""},
	{"id": "bag2", "title": "SAC\n12 PLACES", "price": 800, "pos": PAD_SPOTS["bag"], "req": "bag"},
	{"id": "garden2", "title": "PLUS DE\nPARCELLES", "price": 600, "pos": PAD_SPOTS["garden"], "req": "z_garden"},
	{"id": "robot_cut", "title": "ROBOT\nCOUPE", "price": 1200, "pos": PAD_SPOTS["board"], "req": "z_garden"},
	{"id": "z_forest", "title": "OUVRIR\nLA FORÊT", "price": 1200, "pos": PAD_SPOTS["forest"], "req": "z_garden"},
	{"id": "potatoes", "title": "CHAMP DE\nPATATES", "price": 1300, "pos": PAD_SPOTS["garden"], "req": "garden2"},
	{"id": "auto_grill", "title": "GRILL\nAUTO", "price": 1000, "pos": PAD_SPOTS["grill"], "req": "grill3"},
	{"id": "auto_water", "title": "ARROSAGE\nAUTO", "price": 900, "pos": PAD_SPOTS["garden"], "req": "garden2"},
	{"id": "runner", "title": "EMBAUCHER\nUN LIVREUR", "price": 1700, "pos": PAD_SPOTS["deliver"], "req": "cashier"},
	{"id": "auto_harvest", "title": "RÉCOLTE\nAUTO", "price": 1400, "pos": PAD_SPOTS["garden"], "req": "auto_water"},
	{"id": "reserve", "title": "RÉSERVE\nFRIGOS", "price": 1600, "pos": PAD_SPOTS["fridge"], "req": "z_garden"},
	{"id": "rancher", "title": "ÉLEVEUR", "price": 1900, "pos": PAD_SPOTS["cows"], "req": "employee"},
	{"id": "forest2", "title": "CHAMPIGNONS\nx2", "price": 2000, "pos": PAD_SPOTS["forest"], "req": "z_forest"},
	{"id": "z_goats", "title": "OUVRIR\nLES CHÈVRES", "price": 2900, "pos": PAD_SPOTS["goats"], "req": "z_forest"},
	{"id": "auto_forest", "title": "CUEILLEUR\nAUTO", "price": 2900, "pos": PAD_SPOTS["forest"], "req": "forest2"},
	{"id": "fast_cheese", "title": "FROMAGERIE\nRAPIDE", "price": 3600, "pos": PAD_SPOTS["cheese"], "req": "z_goats"},
	{"id": "auto_milk", "title": "TRAITE\nAUTO", "price": 4200, "pos": PAD_SPOTS["goats"], "req": "z_goats"},
	{"id": "ads", "title": "PANNEAU\nPUB", "price": 4500, "pos": PAD_SPOTS["sales"], "req": "z_garden"},
	{"id": "z_lake", "title": "OUVRIR\nLE LAC", "price": 5800, "pos": PAD_SPOTS["lake"], "req": "z_goats"},
	{"id": "runner2", "title": "2e LIVREUR", "price": 6000, "pos": PAD_SPOTS["deliver"], "req": "runner"},
	{"id": "pro_rod", "title": "CANNE\nPRO", "price": 5200, "pos": PAD_SPOTS["lake"], "req": "z_lake"},
	{"id": "auto_fish", "title": "FILET DE\nPÊCHE", "price": 7800, "pos": PAD_SPOTS["lake"], "req": "pro_rod"},
	{"id": "terrace", "title": "TERRASSE", "price": 9000, "pos": PAD_SPOTS["terrace"], "req": "z_lake"},
	{"id": "bag3", "title": "SAC\n16 PLACES", "price": 10500, "pos": PAD_SPOTS["bag"], "req": "bag2"},
	{"id": "lights", "title": "GUIRLANDES", "price": 11500, "pos": PAD_SPOTS["truck"], "req": "terrace"},
]

const UP_MSG := {
	"garden2": "Plus de parcelles !", "auto_water": "Arrosage automatique !", "auto_harvest": "Récolte automatique !",
	"robot_cut": "Robot coupe !", "bag2": "Sac : 12 places !", "auto_grill": "Le grill retourne tout seul !",
	"rancher": "L'éleveur remplit une cagette de steaks !", "forest2": "Deux fois plus de champignons !",
	"auto_forest": "Le cueilleur remplit une cagette !", "auto_milk": "Traite automatique !",
	"fast_cheese": "Fromagerie 2x plus rapide !", "ads": "Les clients VIP viennent 2x plus souvent !", "pro_rod": "Canne pro !",
	"auto_fish": "Le filet pêche tout seul !", "potatoes": "Champ de patates !",
	"terrace": "Terrasse : ventes +20 % !", "reserve": "Réserve : +20 places par ingrédient !", "lights": "Guirlandes : les clients laissent des pourboires !",
	"bag3": "Sac : 16 places !",
}

const ZONE_HELP := {
	"potatoes": ["Des frites !", "Plante des patates au fond du potager.\nPose-les sur la PLANCHE collée à la FRITERIE, à côté du barnum : une fois coupées, elles glissent dans la machine.\n\nAchète ensuite le Menu Frites sur l'affiche MENU du camion."],
	"z_garden": ["Le potager est ouvert !", "Tape une parcelle pour PLANTER, tape encore pour ARROSER.\nQuand c'est mûr, marche dessus pour cueillir.\n\nCoupe salades et tomates sur la PLANCHE (en cuisine), puis apporte-les au camion."],
	"z_forest": ["La forêt est ouverte !", "Des champignons poussent dans la clairière.\nMarche sur les touffes brunes pour les cueillir, TAPE 3 fois les gros rouges.\nIls repoussent ! Coupe-les ensuite sur la planche : les clients veulent du Forestier !"],
	"z_goats": ["Les chèvres sont là !", "RESTE APPUYÉ sur une chèvre pour remplir la jauge et obtenir une brique de lait.\nLa fromagerie la transforme en fromage."],
	"z_lake": ["Le lac est ouvert !", "Va au bout du ponton et tape pour lancer ta ligne.\nQuand ça mord, TAPE vite !\nMets le poisson dans la friteuse pour le Fish Burger."],
}

## Première fois qu'on porte un ingrédient : où il va et comment il marche (une seule fois).
const ITEM_HELP := {
	"lettuce": ["Nouvel ingrédient : salade !", "Pose ça sur la PLANCHE (en cuisine, à côté du camion) et tape 3 fois pour couper."],
	"tomato": ["Nouvel ingrédient : tomate !", "Pose ça sur la PLANCHE (en cuisine, à côté du camion) et tape 3 fois pour couper."],
	"mushroom": ["Nouvel ingrédient : champignons !", "Pose ça sur la PLANCHE (en cuisine, à côté du camion) et tape 3 fois pour couper."],
	"milk": ["Nouvel ingrédient : lait !", "Apporte ça au poste FROMAGERIE, à côté de l'enclos des chèvres : la machine le transforme toute seule."],
	"fish": ["Nouvel ingrédient : poisson !", "Apporte ça au poste FRITEUSE, près du ponton : la machine le prépare toute seule."],
	"potato": ["Nouvel ingrédient : patates !", "Pose ça sur la PLANCHE collée à la FRITERIE, à côté du barnum derrière le camion.\nTape 3 fois pour couper : ça part tout seul dans la machine."],
	"potato_cut": ["C'est coupé !", "Apporte ça au poste FRITERIE, à côté du barnum derrière le camion : la machine s'occupe du reste."],
}
## Explication des améliorations importantes, au moment de l'achat (une seule fois).
const PAD_HELP := {
	"employee": ["Ton commis est là !", "Il remplit le FOUR et apporte ce qui en sort sous le barnum.\n\nChaque employé travaille le temps payé (la première heure est offerte), puis va dormir au COIN REPOS, en haut à gauche.\nMarche sur « PAYER L'ÉQUIPE » là-bas : tu choisis qui tu payes et pour combien de temps (10, 20, 30 min ou 1 h)."],
	"cashier": ["Ton vendeur est là !", "Il sert les clients à la fenêtre du camion à ta place : tu peux aller cuisiner."],
	"runner": ["Ton livreur est là !", "Il apporte tout seul les ingrédients prêts au barnum derrière le camion.\nQuand il a le temps, il vide aussi les CAGETTES et porte tout aux machines."],
	"runner2": ["2e livreur !", "Deux livreurs : le barnum se remplit deux fois plus vite."],
	"rancher": ["Le fermier est là !", "Il tape les vaches dans l'enclos et range les steaks crus dans une CAGETTE : à toi (ou au livreur) de les porter au grill."],
	"robot_cut": ["Robot coupe !", "La PLANCHE coupe toute seule : pose juste les légumes dessus."],
	"auto_fish": ["Le bateau de pêche !", "Un pêcheur tourne sur l'eau : sa pêche va dans une CAGETTE au bord.\nToi ou un livreur la portez ensuite au poste FRITEUSE."],
	"auto_harvest": ["Récolte automatique !", "Ce qui est mûr va seul dans la CAGETTE au bord du POTAGER.\nMarche sur sa zone pour la vider, puis porte tout à la PLANCHE (ce qui vient du champ du fond va à la planche collée à la FRITERIE).\nUn livreur le fait aussi quand il a le temps."],
	"auto_forest": ["Cueilleur automatique !", "La cueillette va seule dans la CAGETTE au bord de la FORÊT.\nVide-la et porte tout à la PLANCHE (un livreur le fait aussi)."],
	"auto_milk": ["Traite automatique !", "La traite va seule dans la CAGETTE à côté de la FROMAGERIE.\nVide-la et porte tout à la FROMAGERIE (un livreur le fait aussi)."],
	"terrace": ["La terrasse !", "En bas à droite, sous le lac : des clients vont y manger.\nToutes les ventes rapportent +20 %."],
	"reserve": ["La réserve est là !", "Barnum plein ? Ce que tu déposes part dans les FRIGOS derrière le barnum.\nIls remplissent le barnum tout seuls dès qu'il y a de la place (+20 par ingrédient)."],
	"lights": ["Les guirlandes !", "La place est illuminée : 1 client sur 3 laisse un pourboire (+25 %)."],
	"ads": ["Le panneau pub !", "Il attire les clients VIP : ils viennent 2 fois plus souvent et paient x3."],
}

var obstacles: Array[Rect2] = []
var player: Player
var day: DayCycle
var seasons: Seasons
var employee: Employee
var cashier: Node3D
var truck_roof: Node3D
var in_truck: bool = false
var cam_focus := Vector3.ZERO
var camera: Camera3D
var ui: GameUI
var arrow: Node3D

var grill: Grill
var mill: Mill
var oven: Oven
var counter: Counter
var trash: TrashBin
var trash_wait: float = 0.0
var reserve: Node3D
var stations: Array[Station] = []
var planche: CuttingBoard
var crate_fruit: Crate            # Plage : fruits coupés, entre la planche à fruits et le mixeur
var planche_frites: CuttingBoard   # planche à patates, à côté de la friterie
# Cagettes : les automatismes y rangent leur production, on la porte ensuite aux machines
var crates: Array[Crate] = []
var crate_garden: Crate
var crate_forest: Crate
var crate_milk: Crate
var crate_fish: Crate
var crate_steak: Crate
## Le fermier (éleveur) au travail dans l'enclos, et sa place d'attente.
var farmer: Node3D
const FARMER_POST := Vector3(-7.3, 0, -1.5)
const STEAK_CRATE_POS := Vector3(-5.2, 0, -1.8)
## Le rond des cagettes est toujours devant la caisse (en bas à l'écran).
const CRATE_ZONE := Vector3(0, 0, 1.3)
var farmer_busy := false
# Coin repos et salaires de l'équipe
var rest: RestArea
var staff_t: float = 0.0
var pay_wait: float = 0.0
var pay_armed: bool = true
var cashier_zzz: Label3D
var rancher_rest: Node3D
var cheese: Processor
var fryer: Processor
var fishing: FishingSpot
var runner: Runner
var runner2: Runner
var plots: Array[GardenPlot] = []
var mushrooms: Array[MushroomPatch] = []
var red_mushrooms: Array[BigMushroom] = []
var sprinklers: Sprinklers
var friterie: Processor
var gnome: Gnome
var fish_boat: FishBoat
var duck: Duck
var walkways: Node3D
var trophy: Node3D
var trophies: Array[Node3D] = []
var traveling := false
var barnum_roof: Node3D
var ach_t: float = 0.0
var last_pos := Vector3.ZERO
var walk_acc: float = 0.0
var goats: Array[Goat] = []
var zone_locks: Dictionary = {}
var auto_forest_t: float = 3.0
var rancher_t: float = 5.0
var cows: Array[Cow] = []
var wheat_plants: Array[WheatPlant] = []
var pickups: Array[Pickup] = []
var queue: Array[Customer] = []
var pads: Dictionary = {}

var customer_t: float = 1.5
var serve_t: float = 0.0
var pay_t: float = 0.0
var full_warn_t: float = 0.0
var time: float = 0.0

# Toucher : glisser = joystick, toucher court = tape
var touching: bool = false
var joy_active: bool = false
var last_level: int = 0
const GATE_POS := Vector3(13.0, 0, -16.5)     # portail magique : en haut à droite de la carte
var board_mark: Label3D
var workshop_mark: Label3D
## Affiche « MENU » collée sur le camion (à droite de la vitre du chauffeur) : ouvre les recettes.
const POSTER_LOCAL := Vector3(-0.72, 2.3, 1.23)
var poster: Node3D
var poster_mark: Label3D
var poster_halo: StandardMaterial3D
var poster_paper: StandardMaterial3D
var gate: PortalGate
var gate_sleep: Node3D      # arche endormie (avant la fin du monde)
var terrace: Node3D
var lights: Node3D
var dine_busy: Dictionary = {}       # place de la terrasse -> client qui y mange
var chapter_seen: int = -2
var gate_armed: bool = false
var touch_start := Vector2.ZERO
var touch_time: float = 0.0
var joy_vec := Vector2.ZERO
const JOY_DEAD := 0.2
var pad_hold := 0.0              # temps à l'arrêt sur place avec le pouce encore posé
var pad_still := 0.0             # temps passé à l'arrêt (achat des zones jaunes)
var walk_input := Vector2.ZERO   # direction demandée (doigt ou clavier)


func _ready() -> void:
	randomize()
	if Dev.enabled():
		Dev.prepare(self)
	KayModel.warm_up()
	World.build_environment(self)
	_build_lights()
	World.build_scenery(self, obstacles)
	DecorPlus.build(get_node("Decor") as Node3D, obstacles)
	_build_stations()
	_build_animals_and_field()

	_build_player()
	ui = GameUI.new()
	add_child(ui)

	truck_roof = get_node("Decor/Truck/Roof") as Node3D
	_build_poster(get_node("Decor/Truck") as Node3D)
	barnum_roof = get_node("Decor/Barnum/Roof") as Node3D
	_open_owned_zones()
	_build_walkways()
	_build_festival(false)
	_update_boat()
	_build_ambience()
	for i in Game.shop_level("cow_plus"):
		_add_cow()
	if Game.has("campaign_done") or not Game.worlds_done.is_empty():
		_place_trophy(false)
	Seasons.tint_trees(get_node("Decor") as Node3D)
	Seasons.winter_trees(get_node("Decor") as Node3D)
	seasons = Seasons.new()
	seasons.main = self
	add_child(seasons)
	Models.bake_static(get_node("Decor") as Node3D)
	ui.picker.go.connect(_travel)
	_update_gate(false)
	_welcome()
	_connect_menu()
	last_pos = player.position
	_refresh_pads()
	_hire_owned()
	Game.unlocked.connect(_on_unlocked)
	Game.apply_quality(get_tree())
	Game.offline_ready.connect(_show_offline)
	_update_hint()
	if Game.offline_gain > 0 or not Staff.resting().is_empty():
		_show_offline.call_deferred()
	if Dev.enabled():
		Dev.attach(self)


## Lampes et cycle jour / soir.
func _build_lights() -> void:
	DayCycle.reset()
	DayCycle.lamp(self, World.TRUCK_POS + Vector3(0.9, 2.7, 2.2), Color("ffd08a"), 3.0, 8.0)   # comptoir du camion
	DayCycle.lamp(self, Vector3(0, 3.2, -5.5), Color("ffc878"), 2.4, 10.0)                       # guirlande des postes
	DayCycle.lamp(self, World.BARNUM_POS + Vector3(0, 2.3, 1.5), Color("ffd08a"), 1.4, 6.0)
	day = DayCycle.new()
	add_child(day)
	day.setup(self)


## Le chef, la caméra, la flèche du tutoriel et les « ! » des panneaux.
func _build_player() -> void:
	player = Player.new()
	player.main = self
	player.position = Vector3(0, 0, -3.5)
	add_child(player)

	camera = Camera3D.new()
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.fov = 56.0
	camera.far = 300.0
	add_child(camera)
	camera.position = player.position + CAM_OFFSET
	cam_focus = player.position + Vector3(0, 0, -1.5)
	camera.look_at(cam_focus)

	arrow = Models.arrow()
	add_child(arrow)
	# « ! » au-dessus du panneau-ardoise quand il y a du nouveau dans le menu
	board_mark = Models.label(self, "!", BOARD_POS + Vector3(0, 2.5, 0), 260, Color("ffd23f"))
	board_mark.outline_size = 30
	board_mark.visible = false
	_build_workshop()


## Zones déjà achetées ouvertes, les autres derrière leur barrière.
func _open_owned_zones() -> void:
	for id in World.ZONES:
		if Game.has(id):
			_open_zone(id)
		else:
			var lock := ZoneLock.new()
			lock.rect = World.ZONES[id]
			lock.title = {"z_garden": "POTAGER", "z_forest": "FORÊT", "z_goats": "CHÈVRES", "z_lake": "LAC"}[id]
			lock.main = self
			add_child(lock)
			zone_locks[id] = lock
	if Game.has("potatoes"):
		_open_potatoes()
	if Game.has("reserve"):
		_build_reserve(false)


## Neige, pétales, oiseaux, papillons et petits animaux.
func _build_ambience() -> void:
	if WorldSkin.arctic():
		player.add_child(Arctic.snowfall())
	elif WorldSkin.japan():
		player.add_child(Japan.petals())
	if not WorldSkin.arctic():
		add_child(SkyBirds.new())
	if not WorldSkin.arctic():
		add_child(Butterflies.new())
	var wl := Wildlife.new()
	wl.main = self
	add_child(wl)


func _welcome() -> void:
	if WELCOME.has(Game.world) and not Game.has("welcome"):
		Game.unlocks["welcome"] = true
		ui.show_banner.call_deferred(WELCOME[Game.world][0], WELCOME[Game.world][1])


## Boutons du menu et réglages du son.
func _connect_menu() -> void:
	ui.menu.bought.connect(_on_shop_bought)
	ui.menu.hat_changed.connect(func() -> void: player.set_hat(Game.hat))
	ui.menu.sound_changed.connect(func() -> void:
		Sfx.apply_settings()
		Game.save_meta())
	Sfx.listener = player
	Sfx.apply_settings()


## Machines et équipe déjà achetées.
func _hire_owned() -> void:
	_apply_grill_level()
	grill.auto_flip = Game.has("auto_grill")
	if Game.has("runner"):
		_spawn_runner(false)
	if Game.has("runner2"):
		_spawn_runner(false)
	if Game.has("cashier"):
		_spawn_cashier(false)
	if Game.has("auto_mill"):
		mill.set_auto(true)
	if Game.has("employee"):
		_spawn_employee(false)
	rest = RestArea.new()
	add_child(rest)
	obstacles.append(Rect2(RestArea.POS.x - 3.8, RestArea.POS.z - 3.0, 7.6, 0.8))
	for id in Staff.hired():
		Staff.ensure(id)
	_ensure_crates()
	_update_staff(true)


func _build_stations() -> void:
	grill = Grill.new()
	grill.main = self
	grill.position = Vector3(-5.6, 0, -6.0)
	add_child(grill)
	obstacles.append(Rect2(-6.6, -6.5, 2.4, 1.0))

	mill = Mill.new()
	mill.main = self
	mill.position = Vector3(10.0, 0, -5.4)
	add_child(mill)
	obstacles.append(Rect2(9.1, -6.3, 1.8, 1.8))

	oven = Oven.new()
	oven.main = self
	oven.position = Vector3(5.0, 0, -5.4)
	add_child(oven)
	obstacles.append(Rect2(4.1, -6.2, 1.8, 1.6))

	counter = Counter.new()
	counter.main = self
	counter.position = World.BARNUM_POS
	add_child(counter)

	# Poubelle à droite du barnum : vider son sac quand on est bloqué
	trash = TrashBin.new()
	trash.main = self
	trash.position = World.BARNUM_POS + Vector3(5.1, 0, -1.0)
	add_child(trash)
	obstacles.append(Rect2(trash.position.x - 0.45, trash.position.z - 0.45, 0.9, 0.9))

	stations = [grill, mill, oven, counter]


func _add_cow() -> void:
	var c := Cow.new()
	c.bounds = World.PEN
	c.position = Vector3(randf_range(-12.5, -7.5), 0, randf_range(-1.5, 3.5))
	if WorldSkin.beach():
		# Cocotiers bien espacés dans la cocoteraie
		var spots := [Vector3(-11.6, 0, -1.2), Vector3(-8.4, 0, -0.6), Vector3(-10.0, 0, 1.6), Vector3(-12.2, 0, 3.4), Vector3(-8.2, 0, 3.2), Vector3(-10.4, 0, -1.8)]
		c.position = spots[cows.size() % spots.size()]
	add_child(c)
	cows.append(c)


func _build_animals_and_field() -> void:
	for i in 3:
		_add_cow()
	for ix in 4:
		for iz in 4:
			var w := WheatPlant.new()
			w.position = World.FIELD_ORIGIN + Vector3(ix * 1.2, 0, iz * 1.2)
			add_child(w)
			wheat_plants.append(w)


# ------------------------------------------------------------------ boucle

var _q_t := 0.0
var _q_frames := 0


## Qualité automatique : si le téléphone peine (< 40 images/s pendant les 15 premières secondes),
## on passe en graphismes « économie », une seule fois, et on s'en souvient.
func _auto_quality(delta: float) -> void:
	if Game.quality != "auto" or Game.quality_auto_low or Game.perf_mode or _q_t < 0.0:
		return
	_q_t += delta
	_q_frames += 1
	if _q_t < 3.0:
		_q_frames = 0
		return
	if _q_t >= 18.0:
		if _q_frames / (_q_t - 3.0) < 40.0:
			Game.quality_auto_low = true
			Game.save_meta()
			Game.apply_quality(get_tree())
		_q_t = -1.0


func _process(delta: float) -> void:
	_auto_quality(delta)
	time += delta
	touch_time += delta
	full_warn_t -= delta

	_update_gate_trigger()
	# Pouce posé presque au centre du joystick : le chef ne bouge pas
	var input := joy_vec if joy_vec.length() >= JOY_DEAD else Vector2.ZERO
	var kb := Vector2(
		float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_Q)),
		float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_Z)))
	if kb != Vector2.ZERO:
		input = kb.normalized()
	if ui.blocking():
		input = Vector2.ZERO
	var spd := 5.5 * (1.0 + 0.08 * Game.shop_level("speed"))
	if World.Z_GARDEN.has_point(Vector2(player.position.x, player.position.z)):
		spd *= 1.0 + 0.1 * Game.shop_level("walkway")
	player.speed = spd
	walk_input = input
	player.move(input, delta)
	_update_truck(delta)
	walk_acc += flat_dist(player.position, last_pos)
	last_pos = player.position
	if walk_acc >= 1.0:
		Game.add_stat("walked", int(walk_acc))
		walk_acc -= int(walk_acc)
	_update_achievements(delta)

	_process_carrier(player, delta)
	for h in helpers():
		if h != null and not h.asleep:
			_process_carrier(h, delta)
	_update_milking(delta)
	_update_automation(delta)
	staff_t -= delta
	if staff_t <= 0.0:
		staff_t = 0.5
		_update_staff(false)
	_update_pay(delta)
	_update_goal_hint(delta)
	_update_customers(delta)
	_update_pads(delta)
	_update_arrow(delta)
	ui.set_bag(player.stack.size(), player.capacity())

	var ground := Vector3(player.position.x, 0, player.position.z)
	var cam_target := ground + (CAM_OFFSET_TRUCK if in_truck else CAM_OFFSET)
	var k := 1.0 - exp(-6.0 * delta)
	camera.position = camera.position.lerp(cam_target, k)
	cam_focus = cam_focus.lerp(ground + Vector3(0, 0.5 if in_truck else 0.0, -1.5 if not in_truck else 0.6), k)
	camera.look_at(cam_focus)


func _process_carrier(c: Carrier, delta: float) -> void:
	var is_player := c == player
	# Ramasser les objets au sol
	for p in pickups.duplicate():
		if not p.ready_to_pick() or not c.collects(p.type):
			continue
		if flat_dist(p.position, c.position) > PICK_R:
			continue
		if c.is_full():
			if is_player:
				_warn_full()
			break
		pickups.erase(p)
		c.add_item(p.type)
		p.queue_free()
		if is_player:
			Sfx.play("pick", -4.0)
			on_event("pick_" + p.type)
	# Récolter le blé
	if c.collects("wheat"):
		for w in wheat_plants:
			if w.ripe and flat_dist(w.position, c.position) < 0.8:
				if c.is_full():
					if is_player:
						_warn_full()
					break
				w.harvest()
				c.add_item("wheat")
				if is_player:
					on_event("harvest")
	# Cueillir au potager
	if is_player:
		for pl in plots:
			if pl.is_ripe() and flat_dist(pl.position, c.position) < 0.8:
				if c.is_full():
					_warn_full()
					break
				c.add_item(pl.harvest())
				Sfx.play("pick", -4.0)
				on_event("pick_crop")
		for mp in mushrooms:
			if mp.ripe and flat_dist(mp.position, c.position) < 0.8:
				if c.is_full():
					_warn_full()
					break
				mp.harvest()
				# Une touffe donne 1 ou 2 champignons
				for k in 1 + randi() % 2:
					if not c.is_full():
						c.add_item("mushroom")
						Game.add_stat("picked_mushroom")
				if is_player:
					Sfx.play("pick", -4.0)
	# Cagettes : on se sert en marchant sur la zone (le chef prend tout, un livreur ce qu'il est venu chercher)
	for cr in crates:
		if cr.take_cd > 0.0 or flat_dist(cr.zone, c.position) > cr.deposit_r or cr.items.is_empty():
			continue
		if c.is_full():
			if is_player:
				_warn_full()
			continue
		var ct := cr.take_for(c)
		if ct != "":
			c.add_item(ct)
			cr.take_cd = 0.15
			if is_player:
				Sfx.play("pick", -5.0)
				if not Game.has("help_crate"):
					Game.unlocks["help_crate"] = true
					ui.toast("Cagette vidée : apporte ça à la bonne machine")
	# (il faut rester un instant dessus : on ne vide pas son sac en passant à côté)
	if is_player and trash != null:
		if flat_dist(trash.zone, c.position) < trash.deposit_r:
			trash_wait += delta
		else:
			trash_wait = 0.0
	# Déposer dans les postes
	c.deposit_cd -= delta
	if c.deposit_cd > 0.0:
		return
	# Poubelle : seul le chef jette. Il reste dessus un instant, puis choisit quoi jeter.
	# (une seule ouverture par passage : il faut ressortir de la zone pour rouvrir)
	if is_player and trash != null and not c.stack.is_empty() and trash_wait > 0.6 and trash_wait < 100.0:
		trash_wait = 100.0
		if not ui.blocking():
			ui.trash_panel.open()
		return
	for st in stations:
		if flat_dist(st.zone, c.position) > st.deposit_r:
			continue
		# Mixeur : un livreur n'y pose que les fruits qu'il est venu y porter (pas ceux du barnum)
		if st is Blender and not is_player and not (c is Runner and (c as Runner).to_blender):
			continue
		for i in range(c.stack.size() - 1, -1, -1):
			var t: String = c.stack[i]
			if st.accepts(t):
				var from := c.top_position()
				c.take_item(t)
				st.deposit(t)
				_fly_item(t, from, st.drop_point())
				c.deposit_cd = 0.13
				if is_player:
					Sfx.play("drop", -6.0)
					on_event("dep_" + t)
				return


func _warn_full() -> void:
	if full_warn_t <= 0.0:
		ui.toast("Sac plein !")
		full_warn_t = 2.0


# ------------------------------------------------------------------ clients

func _update_customers(delta: float) -> void:
	customer_t -= delta
	# Le nombre de clients monte tout seul avec le niveau (raisonnable : -6 % d'attente par niveau,
	# plafonné), plus besoin d'amélioration pour ça.
	var lv := Levels.level()
	var rush: float = max(pow(0.96, lv - 1), 0.6)
	var max_queue: int = min(5 + (lv - 1) / 4, 7)
	if customer_t <= 0.0 and queue.size() < (10 if Game.perf_mode else max_queue):
		customer_t = randf_range(4.0, 7.0) * rush
		if Game.perf_mode:
			customer_t = 1.0
		var c := Customer.new()
		c.position = CUSTOMER_SPAWN + Vector3(0, 0, randf_range(-0.3, 0.3))
		c.order = Recipes.order_from(Recipes.pick())
		# Client VIP : couronne, commande la meilleure recette, paie x3, mais n'attend pas longtemps
		var has_vip := false
		for q in queue:
			if q.vip:
				has_vip = true
		if Game.has("z_garden") and Game.stat("served") >= 25 and not has_vip and randf() < (0.28 if Game.has("ads") else 0.14):
			c.vip = true
			var av := Recipes.available()
			c.order = Recipes.order_from(av[av.size() - 1])
		add_child(c)
		if c.vip:
			queue.insert(min(1, queue.size()), c)
			Sfx.play("vip", 0.0, 0.05, World.SERVE_SPOT)
			ui.toast("Un client VIP arrive !")
		else:
			queue.append(c)
	for c in queue.duplicate():
		if c.vip and c.vip_t <= 0.0:
			queue.erase(c)
			c.leave_sad(CUSTOMER_EXIT)
			Game.add_stat("vip_lost")
			Sfx.play("sad", -2.0, 0.05, World.SERVE_SPOT)
			float_text("Trop long !", c.position + Vector3(0, 3.0, 0), Color("ff9a8a"))
	for i in queue.size():
		queue[i].target = QUEUE_START + Vector3(i * 1.15, 0, 0)
	if queue.is_empty():
		return
	var first := queue[0]
	var server_here := (cashier != null and Staff.active("cashier")) or (in_truck and flat_dist(player.position, counter.serve_spot) < 0.8)
	var ok := counter.can_serve(first.order)
	counter.needs_server = first.arrived() and ok and not server_here
	counter.missing = ""
	if first.arrived() and not ok:
		var names: Array = []
		for m in counter.missing_for(first.order):
			names.append(Recipes.label_of(m))
		counter.missing = ", ".join(names)
		first.wait_front += delta
		if first.wait_front > 20.0 and first.order["id"] != "classic" and not first.vip:
			first.wait_front = 0.0
			Game.add_stat("downgrade")
			first.set_order(Recipes.classic())
			float_text("Bon... un Classique alors !", first.position + Vector3(0, 3.4, 0), Color("ffd0a0"))
	if first.arrived() and ok and server_here:
		serve_t += delta
		if serve_t > 0.6:
			serve_t = 0.0
			var price: int = first.order["price"] * (3 if first.vip else 1) * Monet.mult()
			if Game.has("terrace"):
				price = int(round(price * Festival.BONUS_TERRACE))
			counter.serve(first.order)
			Game.add_stat("served")
			Game.add_stat("served_" + String(first.order["id"]))
			Levels.add_xp(int(round(int(first.order["price"]) / 5 * (2 if first.vip else 1))))
			if first.vip:
				Game.add_stat("served_vip")
				float_text("VIP ravi !", first.position + Vector3(0, 3.3, 0), Color("ffd23f"))
			Sfx.play("coin", -3.0, 0.08, World.SERVE_SPOT)
			_fly_item("burger", counter.drop_point(), counter.serve_spot + Vector3(0, 0.6, 0))
			queue.remove_at(0)
			var spot: Variant = _free_dine_spot() if Game.has("terrace") and randf() < 0.45 else null
			if spot is Vector3:
				dine_busy[spot] = first
				first.go_dine(spot, _table_of(spot), Festival.DINE_GATE, CUSTOMER_EXIT)
			else:
				first.give_burger(CUSTOMER_EXIT)
			Game.add_money(price)
			float_text("+%d $" % price, first.position + Vector3(0, 2.6, 0), Color("ffd23f"))
			# Guirlandes : l'ambiance plaît, 1 client sur 3 laisse un pourboire (+25 %)
			if Game.has("lights") and randf() < 0.35:
				var tip: int = max(1, int(round(price * 0.25)))
				Game.add_money(tip)
				Game.add_stat("tips")
				float_text("Pourboire +%d $" % tip, first.position + Vector3(0.6, 3.2, 0), Color("ff9ae0"))
			on_event("served")
	else:
		serve_t = 0.0


# ------------------------------------------------------------------ achats

func _refresh_pads() -> void:
	# 1. les achats faits disparaissent
	for id: String in pads.keys():
		if Game.has(id):
			var old: UnlockPad = pads[id]
			Models.puff(self, old.position + Vector3(0, 0.5, 0))
			old.queue_free()
			pads.erase(id)
	# 2. les ronds déjà vus ou commencés à payer d'abord : un rond affiché ne disparaît jamais tout seul,
	#    même après avoir relancé le jeu (ils sont notés dans pad_paid)
	for d in pad_defs:
		if Game.pad_paid.has(d["id"]) and (int(Game.pad_paid[d["id"]]) > 0 or pads.size() < PADS_MAX):
			_show_pad(d)
	# 3. puis les suivants, jusqu'à PADS_MAX
	for d in pad_defs:
		if pads.size() >= PADS_MAX:
			break
		_show_pad(d)
	if terrace == null or lights == null:
		_build_festival(false)
	_update_boat()
	_check_campaign()
	_update_gate(false)


## Affiche un rond si c'est possible : pas encore acheté, conditions remplies, emplacement libre.
func _show_pad(d: Dictionary) -> void:
	var id: String = d["id"]
	if Game.has(id) or pads.has(id) or (d["req"] != "" and not Game.has(d["req"])) or _pad_at(d["pos"]):
		return
	var pad := UnlockPad.new()
	pad.id = id
	pad.title = WorldSkin.t(d["title"])
	pad.price = d["price"]
	pad.position = d["pos"]
	add_child(pad)
	pads[id] = pad
	if not Game.pad_paid.has(id):
		Game.pad_paid[id] = 0
	pad.scale = Vector3.ZERO
	pad.create_tween().tween_property(pad, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _pad_at(pos: Vector3) -> bool:
	return pads.values().any(func(p: UnlockPad) -> bool: return flat_dist(p.position, pos) < 1.0)


## Fin de campagne : toutes les zones achetées ET toutes les recettes au menu.
func _check_campaign() -> void:
	if not Game.perf_mode and not Game.world_done() and Campaign.complete():
		_campaign_done()


func _update_pads(delta: float) -> void:
	# On ne paie qu'à l'arrêt ET le pouce lâché : jamais d'achat par erreur
	var thumb: bool = joy_vec != Vector2.ZERO
	pad_hold = pad_hold + delta if thumb and walk_input == Vector2.ZERO and not ui.blocking() else 0.0
	if walk_input != Vector2.ZERO or thumb or ui.blocking():
		pad_still = 0.0
	else:
		pad_still += delta
	pay_t -= delta
	if pay_t > 0.0:
		return
	# Rond déjà entièrement payé (son prix a baissé depuis) : on donne l'amélioration, sans rien demander
	if not ui.blocking():
		for id: String in pads.keys():
			if pads[id].price > 0 and pads[id].remaining() <= 0:
				Levels.add_xp(pads[id].price / 100)
				Game.unlock(id)
				return
	for id in pads.keys():
		var pad: UnlockPad = pads[id]
		if flat_dist(pad.position, player.position) > UnlockPad.TRIGGER:
			if flat_dist(pad.position, player.position) > UnlockPad.TRIGGER + 0.2:
				pad.armed = true
			pad.show_wait(0.0)
			continue
		if not pad.armed:
			if pad_still > UnlockPad.DWELL and not pad.hinted:
				pad.hinted = true
				ui.toast("Tape le rond pour acheter")
			continue
		pad.show_wait(pad_still / UnlockPad.DWELL)
		if pad_hold > 1.0 and not pad.thumb_hinted:
			pad.thumb_hinted = true
			ui.toast("Lève le doigt pour acheter")
		if pad_still < UnlockPad.DWELL:
			continue
		if Game.money <= 0:
			if pad.remaining() > 0:
				ui.toast("Pas assez d'argent")
			return
		var step: int = max(1, int(ceil(pad.price / 40.0)))
		var amount: int = min(step, min(Game.money, pad.remaining()))
		Game.add_money(-amount)
		Game.pad_paid[id] = pad.paid() + amount
		pad.refresh()
		pay_t = 0.03
		if pad.remaining() <= 0:
			pad_still = 0.0
			Levels.add_xp(pad.price / 100)
			Game.unlock(id)
		return


func _on_unlocked(id: String) -> void:
	_update_boat()
	if id in Staff.IDS:
		Game.paid[id] = Staff.now() + Staff.HOUR   # la première heure est offerte
	_ensure_crates()
	if PAD_HELP.has(id) and not Game.has("help_" + id):
		Game.unlocks["help_" + id] = true
		ui.show_banner(PAD_HELP[id][0], PAD_HELP[id][1])
	match id:
		"bag":
			float_text("Sac agrandi : 8 places !", player.position + Vector3(0, 3, 0), Color("9fffa0"))
		"auto_mill":
			mill.set_auto(true)
			float_text("Moulin automatique !", mill.position + Vector3(0, 3, 0), Color("9fffa0"))
		"employee":
			_spawn_employee(true)
		"grill2", "grill3":
			_apply_grill_level()
			float_text("Grill : %d places !" % grill.max_slots, grill.position + Vector3(0, 3, 0), Color("9fffa0"))
		"cashier":
			_spawn_cashier(true)
		"z_garden", "z_forest", "z_goats", "z_lake":
			if zone_locks.has(id):
				(zone_locks[id] as ZoneLock).open()
				zone_locks.erase(id)
			_open_zone(id)
			ui.show_banner(ZONE_HELP[id][0], ZONE_HELP[id][1])
		"potatoes":
			_open_potatoes()
			ui.show_banner(ZONE_HELP[id][0], ZONE_HELP[id][1])
		"garden2":
			_add_plot_row(13.6)
		"auto_water":
			_build_sprinklers()
		"forest2":
			_add_mushrooms(8)
		"robot_cut":
			planche.auto = true
			if planche_frites != null:
				planche_frites.auto = true
		"fast_cheese":
			if cheese != null:
				cheese.duration = 2.0
		"auto_grill":
			grill.auto_flip = true
		"runner", "runner2":
			_spawn_runner(true)
		"terrace", "lights":
			_build_festival(true)
		"reserve":
			_build_reserve(true)
	if UP_MSG.has(id):
		float_text(UP_MSG[id], player.position + Vector3(0, 3, 0), Color("9fffa0"))
	Sfx.play("buy")
	_refresh_pads()
	on_event("unlock")


# ------------------------------------------------------------------ terrasse, guirlandes, kiosque

func _build_festival(animate: bool) -> void:
	var built: Array[Node3D] = []
	if Game.has("terrace") and terrace == null:
		terrace = Festival.build_terrace(self, obstacles)
		built.append(terrace)
	if Game.has("lights") and lights == null:
		lights = Festival.build_lights(self)
		built.append(lights)
	if animate:
		for n in built:
			n.scale = Vector3(1, 0.01, 1)
			n.create_tween().tween_property(n, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			Models.puff(self, (Festival.CENTER if n == terrace else Vector3(0, 0, -6.0)) + Vector3(0, 1.0, 0))


func _free_dine_spot() -> Variant:
	var free: Array[Vector3] = []
	for sp in Festival.dine_spots():
		var c: Variant = dine_busy.get(sp)
		if c == null or not is_instance_valid(c) or (c as Customer).route.size() <= 2 and (c as Customer).pause_t <= 0.0:
			free.append(sp)
	return free.pick_random() if not free.is_empty() else null


func _table_of(spot: Vector3) -> Vector3:
	var best: Vector3 = Festival.TABLES[0]
	for t in Festival.TABLES:
		if t.distance_to(spot) < best.distance_to(spot):
			best = t
	return best


## Premier ingrédient d'un nouveau type dans le sac : on explique où il va (une seule fois).
func _check_item_help() -> void:
	if Game.tut < TUT.size() or ui.blocking():
		return
	for t in player.stack:
		var k := "help_item_" + String(t)
		if Game.has(k):
			continue
		var h: Array = []
		if ITEM_HELP.has(t):
			h = ITEM_HELP[t]
		elif t in Recipes.ingredients() and t != "bread" and t != "steak":
			h = ["Prêt à servir : %s !" % Recipes.label_of(t), "Pose ça sous le BARNUM derrière le camion (PRÉPA).\nLes recettes avec cet ingrédient rapportent plus !"]
		Game.unlocks[k] = true
		if not h.is_empty():
			ui.show_banner(h[0], h[1])
			return


## Début d'un nouveau chapitre : on raconte la suite de l'histoire (une seule fois par chapitre).
func _check_chapter() -> void:
	if Game.tut < TUT.size() or ui.blocking():
		return
	var cur := Campaign.current()
	if chapter_seen == -2:
		# Nouvelle partie : -1 (on racontera le chapitre 1). Partie existante : déjà vu jusqu'au chapitre en cours.
		var fresh: bool = Game.stat("served") < 5
		chapter_seen = int(Game.stats.get("chapter_seen", -1 if fresh else cur))
	if cur == -1 or cur <= chapter_seen:
		return
	var done_i := cur - 1
	chapter_seen = cur
	Game.stats["chapter_seen"] = cur
	Game.save_game()
	Sfx.play("ach")
	var title := "Chapitre %d : %s" % [cur + 1, Campaign.chapter_name(cur)]
	if done_i >= 0:
		title = "✓ %s  →  %s" % [Campaign.chapter_name(done_i), title]
	ui.show_banner(title, Campaign.story(cur), true)


func _campaign_done() -> void:
	if Game.world_done():
		return
	Game.unlocks["campaign_done"] = true
	Game.worlds_done.append(Game.world)
	Game.save_meta()
	Game.save_game()
	_place_trophy(true)
	_update_gate(true)
	var wn: String = Game.WORLD_NAMES[Game.world]
	if Game.waiting_worlds():
		ui.show_banner("Campagne terminée !", "Bravo chef, les %d chapitres de %s sont finis ! Continue à faire grandir ton food truck : les prochains mondes arrivent bientôt." % [Campaign.CHAPTERS.size(), wn])
		return
	ui.show_banner("Campagne terminée !", "Les %d chapitres de %s sont finis. Un portail magique est apparu : prépare ton voyage (niveau %d + prix du billet)." % [Campaign.CHAPTERS.size(), wn, Campaign.PREP_LEVEL])


## Arche magique : visible quand le monde est fini (ou pour revenir dans un monde déjà ouvert).
func _update_gate(animate: bool) -> void:
	if gate != null:
		return
	if not Game.portal_visible():
		_build_sleeping_gate()
		return
	if gate_sleep != null:
		gate_sleep.queue_free()
		gate_sleep = null
	gate = PortalGate.new()
	gate.position = GATE_POS
	add_child(gate)
	obstacles.append(Rect2(GATE_POS.x - 1.55, GATE_POS.z - 0.3, 0.6, 0.6))
	obstacles.append(Rect2(GATE_POS.x + 0.95, GATE_POS.z - 0.3, 0.6, 0.6))
	if animate:
		gate.appear()
		Models.puff(self, GATE_POS + Vector3(0, 1.0, 0))
		Sfx.play("ach")


## Avant la fin du monde : une vieille arche en pierre, endormie, qui donne envie d'aller plus loin.
func _build_sleeping_gate() -> void:
	if gate_sleep != null:
		return
	gate_sleep = Node3D.new()
	gate_sleep.position = GATE_POS
	add_child(gate_sleep)
	var stone := Color("a8a49a")
	for x in [-1.25, 1.25]:
		Models.box(gate_sleep, Vector3(0.5, 2.6, 0.5), stone, Vector3(x, 1.3, 0))
		Models.ball(gate_sleep, 0.22, Color("6fae4a"), Vector3(x + 0.15, 2.0, 0.22), Vector3(1.2, 0.6, 0.6))
	Models.box(gate_sleep, Vector3(3.1, 0.45, 0.6), stone.darkened(0.1), Vector3(0, 2.8, 0))
	Models.cyl(gate_sleep, 1.4, 0.08, Color("8a8478"), Vector3(0, 0.04, 0.2))
	var nxt := Game.next_world()
	var txt := "PORTAIL ENDORMI\n" + ("→ %s" % String(Game.WORLD_NAMES[nxt]).to_upper() if nxt != "" else "D'AUTRES MONDES… BIENTÔT")
	var l := Models.label(gate_sleep, txt, Vector3(0, 3.6, 0), 40, Color("e8dcff"))
	l.outline_size = 10
	Models.label(gate_sleep, "Finis la campagne\npour le réveiller !", Vector3(0, 1.4, 0.4), 30, Color("fff3c4"))
	obstacles.append(Rect2(GATE_POS.x - 1.55, GATE_POS.z - 0.3, 0.6, 0.6))
	obstacles.append(Rect2(GATE_POS.x + 0.95, GATE_POS.z - 0.3, 0.6, 0.6))


func _update_gate_trigger() -> void:
	if gate == null or traveling:
		return
	var d := flat_dist(gate.position, player.position)
	if d > 1.6:
		gate_armed = true
	elif d < 0.75 and gate_armed and not ui.blocking():
		gate_armed = false
		Sfx.play("pop")
		ui.picker.open()


# ------------------------------------------------------------------ zones

func _open_zone(id: String) -> void:
	match id:
		"z_garden":
			_add_plot_row(11.2)
			if Game.has("garden2"):
				_add_plot_row(13.6)
			if Game.has("auto_water"):
				_build_sprinklers.call_deferred()
			planche = CuttingBoard.new()
			planche.main = self
			planche.position = Vector3(-1.4, 0, -6.0)
			planche.auto = Game.has("robot_cut")
			add_child(planche)
			obstacles.append(Rect2(-2.15, -6.45, 1.5, 0.9))
			stations.append(planche)
			_split_boards()
		"z_forest":
			_add_red_mushrooms()
			_add_mushrooms(8)
			if Game.has("forest2"):
				_add_mushrooms(8)
			_add_mushrooms(4 * Game.shop_level("shroom_plus"))
			# Easter egg : un gnome caché derrière les arbres, au fond de la forêt
			gnome = Gnome.new()
			gnome.main = self
			# Plage : la bouteille flotte dans le lagon, à portée du bout du ponton
			gnome.position = Vector3(22.6, 0, 6.7) if WorldSkin.beach() else World.GNOME_POS
			gnome.rotation.y = 0.6
			add_child(gnome)
		"z_goats":
			cheese = Processor.new()
			cheese.main = self
			cheese.title = "FROMAGERIE"
			cheese.input_type = "milk"
			cheese.output_type = "cheese"
			cheese.duration = 2.0 if Game.has("fast_cheese") else 4.0
			cheese.sound = "cheesework"
			cheese.model = Beach.creamery() if WorldSkin.beach() or WorldSkin.arctic() else Props.cheese_machine()
			cheese.zone_off = Vector3(0, 0, -1.5)
			cheese.out_off = Vector3(1.1, 0, -1.4)
			cheese.position = Vector3(8.6, 0, 11.4)
			add_child(cheese)
			obstacles.append(Rect2(7.9, 10.7, 1.4, 1.4))
			stations.append(cheese)
			for i in 3 + Game.shop_level("goat_plus"):
				_add_goat()
		"z_lake":
			fryer = Processor.new()
			fryer.main = self
			fryer.title = "FRITEUSE"
			fryer.input_type = "fish"
			fryer.output_type = "fish_fried"
			fryer.duration = 3.5
			fryer.sound = WorldSkin.fryer_sound()
			fryer.model = Beach.candy_pot() if WorldSkin.beach() else Props.fryer()
			fryer.zone_off = Vector3(0, 0, 1.5)
			fryer.out_off = Vector3(1.0, 0, 1.5)
			fryer.position = Vector3(18.0, 0, -1.2)
			add_child(fryer)
			obstacles.append(Rect2(17.3, -1.7, 1.4, 1.0))
			stations.append(fryer)
			fishing = FishingSpot.new()
			fishing.main = self
			fishing.position = Vector3(21.3, 0, World.PIER_Z)
			fishing.out_spot = Vector3(19.8, 0, World.PIER_Z)
			add_child(fishing)
			# Easter egg : le canard jouet sur la berge
			duck = Duck.new()
			duck.main = self
			duck.position = Vector3(18.2, 0, 8.6)
			add_child(duck)


## Bateau de pêche sur le lac dès que le filet est acheté : la pêche auto se voit.
func _update_boat() -> void:
	if fish_boat == null and Game.has("auto_fish"):
		fish_boat = FishBoat.new()
		add_child(fish_boat)
		Models.puff(self, FishBoat.CENTER + Vector3(0, 0.6, 0))


func _add_goat() -> void:
	var g := Goat.new()
	g.main = self
	g.bounds = Rect2(10.2, 10.6, 6.3, 3.6)
	g.position = Vector3(randf_range(11, 15.5), 0, randf_range(11, 13.5))
	add_child(g)
	goats.append(g)


## Réserve : rangée de frigos derrière le barnum, qui remplit le barnum toute seule.
func _build_reserve(fx: bool) -> void:
	if reserve != null:
		return
	reserve = Node3D.new()
	reserve.position = World.BARNUM_POS + Counter.RESERVE_POS
	add_child(reserve)
	Models.box(reserve, Vector3(4.6, 0.08, 1.5), Color("b9b2a6"), Vector3(0, 0.04, 0))
	for i in 3:
		var f := Node3D.new()
		f.position = Vector3(-1.45 + i * 1.45, 0.08, 0)
		reserve.add_child(f)
		Models.box(f, Vector3(1.25, 2.0, 1.0), Color("eef3f6"), Vector3(0, 1.0, 0))
		Models.box(f, Vector3(1.15, 1.2, 0.04), Color("dfe8ee"), Vector3(0, 1.35, 0.51))
		Models.box(f, Vector3(1.15, 0.6, 0.04), Color("dfe8ee"), Vector3(0, 0.4, 0.51))
		Models.box(f, Vector3(0.06, 0.5, 0.06), Color("9aa6ae"), Vector3(0.45, 1.3, 0.56))
		Models.box(f, Vector3(0.06, 0.3, 0.06), Color("9aa6ae"), Vector3(0.45, 0.45, 0.56))
		var led := Models.box(f, Vector3(0.18, 0.06, 0.03), Color("6fd3ff"), Vector3(-0.35, 1.85, 0.52))
		led.material_override = Models.glow_mat(Color("6fd3ff"), 1.2)
	Models.gloss(reserve)
	Models.label(reserve, "RÉSERVE", Vector3(0, 2.6, 0), 40)
	obstacles.append(Rect2(reserve.position.x - 2.3, reserve.position.z - 0.55, 4.6, 1.1))
	if fx:
		Models.puff(self, reserve.position + Vector3(0, 1.0, 0))


## Champ de patates au fond du potager + friterie à côté du barnum.
func _open_potatoes() -> void:
	for x in [-3.4, -1.6, 1.6, 3.4]:
		var pl := GardenPlot.new()
		pl.main = self
		pl.crop = "potato"
		pl.position = Vector3(x, 0, 15.9)
		add_child(pl)
		plots.append(pl)
		Models.puff(self, pl.position + Vector3(0, 0.4, 0))
	friterie = Blender.new() if WorldSkin.beach() else Processor.new()
	friterie.main = self
	friterie.title = "FRITERIE"
	friterie.input_type = "potato_cut"
	friterie.output_type = "fries"
	friterie.duration = 2.5
	friterie.max_in = 6 if WorldSkin.beach() else 12     # Plage : 6 de chaque fruit
	friterie.sound = WorldSkin.friterie_sound()
	friterie.model = Beach.blender() if WorldSkin.beach() else (Arctic.cocoa_pot() if WorldSkin.arctic() else Props.fryer())
	friterie.zone_off = Vector3(0, 0, 1.5)
	friterie.out_off = Vector3(1.3, 0, 1.3)
	friterie.position = Vector3(-5.0, 0, -14.8)
	add_child(friterie)
	obstacles.append(Rect2(-5.7, -15.3, 1.4, 1.0))
	stations.append(friterie)
	planche_frites = CuttingBoard.new()
	planche_frites.main = self
	planche_frites.title = "PLANCHE"
	planche_frites.only = ["potato"]
	planche_frites.feed = friterie
	planche_frites.position = Vector3(-9.4 if WorldSkin.beach() else -7.6, 0, -14.8)
	planche_frites.auto = Game.has("robot_cut")
	if WorldSkin.beach():
		planche_frites.title = "PLANCHE\nFRUITS"
		planche_frites.only = ["potato", "lettuce", "tomato"]
		planche_frites.per_type = 5
		# Cagette à fruits coupés, entre la planche et le mixeur
		crate_fruit = _make_crate(Recipes.TOPPINGS, Vector3(-7.2, 0, -14.8), CRATE_ZONE, 6)
		planche_frites.side = crate_fruit
	add_child(planche_frites)
	obstacles.append(Rect2(planche_frites.position.x - 0.75, -15.25, 1.5, 0.9))
	stations.append(planche_frites)
	_split_boards()
	if sprinklers != null:
		sprinklers.queue_free()
		sprinklers = null
		_build_sprinklers.call_deferred()


## Plage : dès que la planche à fruits du mixeur est là, celle de la cuisine ne coupe plus que le cacao.
func _split_boards() -> void:
	if WorldSkin.beach() and planche != null and planche_frites != null:
		planche.only = ["mushroom"]
		planche.title = "PLANCHE\nCACAO"


## Passerelles du potager (boutique) : des planches dans les allées.
func _build_walkways() -> void:
	if walkways != null:
		walkways.queue_free()
	walkways = Node3D.new()
	add_child(walkways)
	var lvl := Game.shop_level("walkway")
	if lvl >= 1:
		var w := Props.walkway(7.0, false)
		w.position = Vector3(0, 0.01, 13.0)
		walkways.add_child(w)
	if lvl >= 2:
		for z in [12.4, 14.8]:
			var w := Props.walkway(8.4, true)
			w.position = Vector3(0, 0.01, z)
			walkways.add_child(w)
	if lvl >= 3:
		var w := Props.walkway(8.4, true)
		w.position = Vector3(0, 0.01, 10.0)
		walkways.add_child(w)


func _on_shop_bought(id: String) -> void:
	match id:
		"cow_plus":
			_add_cow()
			Models.puff(self, cows[cows.size() - 1].position + Vector3(0, 0.8, 0))
			ui.toast("Une vache de plus !")
		"goat_plus":
			if Game.has("z_goats"):
				_add_goat()
			ui.toast("Une chèvre de plus !")
		"shroom_plus":
			if Game.has("z_forest"):
				_add_mushrooms(4)
			ui.toast("Plus de champignons !")
		"walkway":
			_build_walkways()
			ui.toast("Passerelles posées !")
		"bag_plus":
			ui.toast("Sac : %d places !" % Game.capacity())
		"speed":
			ui.toast("Le chef court plus vite !")


## Trophées sur le toit du camion : un par monde terminé.
func _place_trophy(animate: bool) -> void:
	if not (Game.world in Game.worlds_done) and Game.has("campaign_done"):
		Game.worlds_done.append(Game.world)
	for c in trophies:
		c.queue_free()
	trophies.clear()
	var n := Game.worlds_done.size()
	for i in n:
		var tr := Props.trophy()
		tr.position = Vector3(0.7 + (i - (n - 1) / 2.0) * 0.9, 3.49, 0)
		truck_roof.add_child(tr)
		trophies.append(tr)
		tr.scale = Vector3.ONE * 1.3
	trophy = trophies[n - 1] if n > 0 else null
	if animate and trophy != null:
		trophy.scale = Vector3.ZERO
		trophy.create_tween().tween_property(trophy, "scale", Vector3.ONE * 1.3, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Sfx.play("ach")


## Passage dans un autre monde par le portail.
func _travel(w: String) -> void:
	if traveling:
		return
	traveling = true
	Sfx.play("ach")
	Models.puff(self, player.position + Vector3(0, 1.0, 0))
	ui.toast("En route pour " + Game.WORLD_NAMES[w] + " !")
	var tw := player.create_tween()
	tw.tween_property(player, "scale", Vector3.ZERO, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await tw.finished
	Game.switch_world(w)
	get_tree().reload_current_scene()


## Succès (vérifiés 2 fois par seconde) + pastille des quêtes.
func _update_achievements(delta: float) -> void:
	if ach_t <= 0.0:
		_check_campaign()
	for tr in trophies:
		tr.rotation.y += delta * 1.2
	ach_t -= delta
	if ach_t > 0.0:
		return
	ach_t = 0.5
	for a in Achievements.check():
		Sfx.play("ach")
		var sub: String = a["desc"]
		if a.has("money"):
			sub += "   +%s $" % GameUI.fmt(a["money"])
		ui.show_banner("★ Succès : " + a["title"], sub)
	var lv := Levels.level()
	if last_level == 0:
		last_level = lv
	elif lv > last_level:
		last_level = lv
		Sfx.play("ach")
		Models.puff(self, player.position + Vector3(0, 2.0, 0))
		Monet.add_credits(Monet.LEVEL_CREDITS)
		var sub := "Ton chef progresse !  +%d crédits" % Monet.LEVEL_CREDITS
		for r in Recipes.LIST:
			if int(Levels.RECIPE_LEVEL[r["id"]]) == lv:
				sub = "Nouvelle recette : tape l'affiche MENU sur le camion (" + String(r["name"]) + ")"
				if not "recipes" in Game.menus_new:
					Game.menus_new.append("recipes")
					Game.save_meta()
		ui.show_banner("▲ Niveau %d !" % lv, sub)
	_check_chapter()
	_check_item_help()
	var pr := Levels.progress()
	ui.set_level(lv, float(pr[0]) / float(pr[1]))
	ui.set_badge(Quests.count_ready() + Levels.count_buyable())
	var news := GameMenu.check_unlocks()
	if not news.is_empty():
		Sfx.play("pop")
		var where: PackedStringArray = []
		if "Recettes" in news:
			where.append("affiche MENU sur le camion = recettes")
		if "Boutique" in news:
			where.append("caddie à côté de ton argent = boutique")
			where.append("panneau ATELIER près du portail = améliorations")
		if "Campagne" in news or "Succès" in news or "Tenue" in news:
			where.append("panneau-ardoise devant le camion")
		ui.show_banner("Nouveau : " + ", ".join(news), "  •  ".join(where))
	var board_new := false
	for id in GameMenu.MODES["board"]:
		if id in Game.menus_new:
			board_new = true
	workshop_mark.visible = "upgrades" in Game.menus_new
	board_mark.visible = board_new or (GameMenu.any_unlocked() and Quests.count_ready() > 0)


## Gros champignons rouges en bordure de clairière : 3 tapes = 3 champignons.
func _add_red_mushrooms() -> void:
	var c := World.FOREST_CLEARING
	for i in 8:
		var side := -1.0 if i % 2 == 0 else 1.0
		var bm := BigMushroom.new()
		bm.main = self
		bm.size = randf_range(1.0, 1.4)
		bm.position = Vector3(c.get_center().x + side * (c.size.x / 2.0 + 0.2), 0, c.position.y + 0.8 + (i / 2) * (c.size.y - 1.6) / 3.0)
		add_child(bm)
		red_mushrooms.append(bm)


## Coins à champignons répartis dans la clairière, bien espacés.
func _add_mushrooms(n: int) -> void:
	var f := World.FOREST_CLEARING.grow(-0.6)
	var added := 0
	var tries := 0
	while added < n and tries < 300:
		tries += 1
		var p := Vector3(randf_range(f.position.x, f.end.x), 0, randf_range(f.position.y, f.end.y))
		var ok := true
		for m in mushrooms:
			if flat_dist(m.position, p) < 1.6:
				ok = false
				break
		if not ok:
			continue
		var mp := MushroomPatch.new()
		mp.position = p
		add_child(mp)
		mushrooms.append(mp)
		Models.puff(self, p + Vector3(0, 0.3, 0))
		added += 1


func _build_sprinklers() -> void:
	if sprinklers != null:
		return
	sprinklers = Sprinklers.new()
	sprinklers.rows = [11.2, 13.6] if Game.has("garden2") else [11.2]
	if Game.has("potatoes"):
		sprinklers.rows.append(15.9)
	add_child(sprinklers)
	sprinklers.scale = Vector3(1, 0.01, 1)
	sprinklers.create_tween().tween_property(sprinklers, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _add_plot_row(z: float) -> void:
	for x in [-3.4, -1.6, 1.6, 3.4]:
		var pl := GardenPlot.new()
		pl.main = self
		pl.crop = "lettuce" if x < 0 else "tomato"
		pl.position = Vector3(x, 0, z)
		add_child(pl)
		plots.append(pl)
		Models.puff(self, pl.position + Vector3(0, 0.4, 0))


## Envoie un objet en vol vers un poste et l'y dépose (automatisations).
func send_to(st: Station, t: String, from: Vector3) -> void:
	match t:
		"fish":
			Game.add_stat("caught_fish")
		"milk":
			Game.add_stat("milk")
		"mushroom":
			Game.add_stat("picked_mushroom")
	st.deposit(t)
	_fly_item(t, from, st.drop_point())


## Envoie un objet produit automatiquement dans une cagette.
func send_crate(cr: Crate, t: String, from: Vector3) -> void:
	match t:
		"fish":
			Game.add_stat("caught_fish")
		"milk":
			Game.add_stat("milk")
		"mushroom":
			Game.add_stat("picked_mushroom")
	cr.store(t)
	_fly_item(t, from, cr.global_position + Vector3(0, 0.6, 0))


## La machine où va un ingrédient brut (pour les livreurs qui vident les cagettes).
func dest_for(t: String) -> Station:
	match t:
		"lettuce", "tomato", "mushroom":
			return planche_frites if planche_frites != null and t in planche_frites.only else planche
		"potato":
			return planche_frites
		"salad", "tomato_slice", "potato_cut":
			return counter     # cagette à fruits coupés de la Plage
		"milk":
			return cheese
		"fish":
			return fryer
		"raw_steak":
			return grill
	return null


func _make_crate(types: Array, pos: Vector3, zone_off: Vector3, per_type: int = Crate.PER_TYPE) -> Crate:
	var cr := Crate.new()
	cr.per_type = per_type
	cr.main = self
	cr.types = types
	cr.zone_off = zone_off
	cr.position = pos
	add_child(cr)
	obstacles.append(Rect2(pos.x - 0.75, pos.z - 0.55, 1.5, 1.1))
	crates.append(cr)
	stations.append(cr)
	return cr


## Une cagette à côté de chaque automatisme acheté.
func _ensure_crates() -> void:
	if crate_garden == null and Game.has("auto_harvest") and planche != null:
		crate_garden = _make_crate(["lettuce", "tomato", "potato"], Vector3(-2.4, 0, 7.0), CRATE_ZONE, 6)
	if crate_forest == null and Game.has("auto_forest") and Game.has("z_forest"):
		crate_forest = _make_crate(["mushroom"], Vector3(-16.4, 0, -3.2), CRATE_ZONE)
	if crate_milk == null and Game.has("auto_milk") and cheese != null:
		crate_milk = _make_crate(["milk"], Vector3(11.2, 0, 6.9), CRATE_ZONE)
	if crate_fish == null and Game.has("auto_fish") and fryer != null:
		crate_fish = _make_crate(["fish"], Vector3(16.0, 0, 2.2), CRATE_ZONE)
	if crate_steak == null and Game.has("rancher"):
		crate_steak = _make_crate(["raw_steak"], STEAK_CRATE_POS, CRATE_ZONE)


## Salaires : celui dont l'heure payée est finie part dormir au coin repos, il revient une fois payé.
func _update_staff(first: bool) -> void:
	if rest == null:
		return
	for h in helpers():
		var id: String = h.staff_id
		var on := Staff.active(id)
		if not on and not h.asleep:
			h.go_rest(rest.spot(id))
			if not first:
				ui.toast("%s en pause : va au COIN REPOS" % String(Staff.NAMES[id]).capitalize())
		elif on and h.asleep:
			h.back_to_work()
	if cashier != null:
		var on_c := Staff.active("cashier")
		var resting_c := cashier_zzz.visible
		if not on_c and not resting_c:
			Models.puff(self, cashier.position + Vector3(0, 1, 0))
			cashier.position = rest.spot("cashier")
			cashier.rotation.y = RestArea.LIE_YAW
			(cashier.get_child(0) as KayModel).set_state(false, false, true)
			cashier_zzz.visible = true
			if not first:
				ui.toast("Vendeur en pause : va au COIN REPOS")
		elif on_c and resting_c:
			cashier.position = World.TRUCK_POS + Vector3(0.9, 0.85, 0.65)
			cashier.rotation.y = 0.0
			(cashier.get_child(0) as KayModel).set_state(false, false, false)
			cashier_zzz.visible = false
			Models.puff(self, cashier.position + Vector3(0, 1, 0))
	# L'éleveur : couché au coin repos quand son heure est finie, sinon au travail dans l'enclos
	var rancher_off := Game.has("rancher") and not Staff.active("rancher")
	if rancher_off and rancher_rest == null:
		var m := KayModel.new("Barbarian")
		m.add_cap(Color("6b8e3a"))
		m.set_state(false, false, true)
		rancher_rest = Node3D.new()
		rancher_rest.add_child(m)
		rancher_rest.position = rest.spot("rancher")
		m.rotation.y = RestArea.LIE_YAW
		Models.label(rancher_rest, "Zzz", Vector3(0.3, 1.6, 0), 40, Color("cfe3ff"))
		add_child(rancher_rest)
		if not first:
			ui.toast("Éleveur en pause : va au COIN REPOS")
	elif not rancher_off and rancher_rest != null:
		rancher_rest.queue_free()
		rancher_rest = null
	# Au travail, il attend dans l'enclos, près de la barrière côté grill
	var rancher_on := Game.has("rancher") and Staff.active("rancher")
	if rancher_on and farmer == null:
		var fm := KayModel.new("Barbarian")
		fm.add_cap(Color("6b8e3a"))
		fm.set_state(false, false)
		farmer = Node3D.new()
		farmer.add_child(fm)
		farmer.position = FARMER_POST
		fm.rotation.y = atan2(-1.0, 0.6)
		add_child(farmer)
		farmer_busy = false
		if not first:
			Models.puff(self, FARMER_POST + Vector3(0, 1, 0))
	elif not rancher_on and farmer != null:
		farmer.queue_free()
		farmer = null
	rest.refresh()


## Zone « PAYER L'ÉQUIPE » : rester dessus un instant ouvre la fenêtre de paie (qui, combien de temps).
func _update_pay(delta: float) -> void:
	if rest == null:
		return
	if flat_dist(rest.pay_zone, player.position) > 1.1:
		pay_wait = 0.0
		pay_armed = true
		return
	pay_wait += delta
	if pay_wait < 0.5 or not pay_armed:
		return
	pay_armed = false
	if Staff.hired().is_empty():
		ui.toast("Embauche d'abord des employés")
	elif not ui.blocking():
		ui.pay_panel.open()


## Paye les employés choisis dans la fenêtre du coin repos.
func pay_staff(ids: Array, secs: float) -> void:
	var cost := Staff.pay(ids, secs)
	if cost <= 0:
		return
	Sfx.play("coin")
	float_text("-%s $" % GameUI.fmt(cost), rest.pay_zone + Vector3(0, 2.2, 0), Color("ffe08a"))
	ui.toast("Payé : au boulot pour %s !" % Staff.fmt_secs(secs))
	_update_staff(false)


func _update_automation(delta: float) -> void:
	# Cueilleur auto : les champignons mûrs partent seuls à la planche
	if Game.has("auto_forest") and crate_forest != null:
		auto_forest_t -= delta
		if auto_forest_t <= 0.0:
			auto_forest_t = 4.0
			var sent := false
			for mp in mushrooms:
				if mp.ripe and crate_forest.accepts_auto("mushroom"):
					mp.harvest()
					send_crate(crate_forest, "mushroom", mp.position + Vector3(0, 0.6, 0))
					sent = true
					break
			# Il ramasse aussi les champignons tombés par terre (gros champignons rouges)
			if not sent:
				for p in pickups:
					if p.type == "mushroom" and crate_forest.accepts_auto("mushroom") and World.FOREST_CLEARING.grow(3.0).has_point(Vector2(p.position.x, p.position.z)):
						pickups.erase(p)
						p.queue_free()
						send_crate(crate_forest, "mushroom", p.position + Vector3(0, 0.4, 0))
						break
	# Éleveur : une vache passe au grill toute seule
	if Game.has("rancher") and Staff.active("rancher"):
		rancher_t -= delta
		if rancher_t <= 0.0:
			rancher_t = Levels.pace(12.0, 7.0)
			if crate_steak != null and crate_steak.accepts_auto("raw_steak") and farmer != null and not farmer_busy:
				var alive_cows := cows.filter(func(c: Cow) -> bool: return c.alive)
				if not alive_cows.is_empty():
					_farmer_go(alive_cows[randi() % alive_cows.size()])


## Jette « n » objets de type t du sac du chef (t = "" : n'importe lesquels, en partant du haut).
func trash_throw(t: String, n: int) -> void:
	var k := 0
	for i in range(player.stack.size() - 1, -1, -1):
		if k >= n:
			break
		if i >= player.stack.size():
			continue
		var tt: String = player.stack[i]
		if t != "" and tt != t:
			continue
		var tfrom: Vector3 = player.top_position()
		player.take_item(tt)
		trash.deposit(tt)
		_fly_item(tt, tfrom, trash.drop_point())
		k += 1
	if k > 0:
		Game.unlocks["help_trash"] = true


## Le fermier va jusqu'à une vache, la tape deux fois, le steak part dans la cagette, puis il revient.
func _farmer_go(c: Cow) -> void:
	farmer_busy = true
	var fm := farmer.get_child(0) as KayModel
	var to := c.position - farmer.position
	to.y = 0
	var stop := farmer.position + to - to.normalized() * 0.9
	fm.rotation.y = atan2(to.x, to.z)
	fm.set_state(true, false)
	var tw := farmer.create_tween()
	tw.tween_property(farmer, "position", stop, max(to.length() / 2.2, 0.2))
	tw.tween_callback(func() -> void:
		fm.play("Interact")
		if is_instance_valid(c) and c.alive:
			c.hit())
	tw.tween_interval(0.45)
	tw.tween_callback(func() -> void:
		if farmer == null:     # sa paie vient de se terminer
			return
		if is_instance_valid(c) and c.alive and c.hit():
			Models.puff(self, c.position + Vector3(0, 0.9, 0))
			if crate_steak != null and crate_steak.accepts_auto("raw_steak"):
				send_crate(crate_steak, "raw_steak", c.position + Vector3(0, 1.0, 0))
		fm.rotation.y = atan2(FARMER_POST.x - farmer.position.x, FARMER_POST.z - farmer.position.z)
		fm.set_state(true, false))
	tw.tween_property(farmer, "position", FARMER_POST, max(stop.distance_to(FARMER_POST) / 2.2, 0.2))
	tw.tween_callback(func() -> void:
		fm.set_state(false, false)
		fm.rotation.y = atan2(-1.0, 0.6)
		farmer_busy = false)


## Traite : on reste appuyé sur une chèvre (doigt ou Espace).
func _update_milking(delta: float) -> void:
	if goats.is_empty() or ui.blocking():
		return
	var g: Goat = null
	if touching and not joy_active and touch_time > 0.2:
		g = _goat_at(_screen_to_ground(touch_start), 1.3)
	elif Input.is_key_pressed(KEY_SPACE):
		g = _goat_at(player.position, 2.6)
	if g == null or flat_dist(g.position, player.position) > TAP_RANGE:
		return
	if count_pickups_type("milk") >= Station.OUT_MAX:
		return
	if g.milk == 0.0 and g.can_milk():
		Sfx.play(WorldSkin.milk_sound(), -5.0, 0.12, g.position)
	if g.milk_step(delta):
		spawn_pickup("milk", g.position + Vector3(0, 1.0, 0), g.position + Vector3(randf_range(-0.6, 0.6), 0, 0.9))
		Game.add_stat("milk")
		Sfx.play("pop")
		Sfx.play(WorldSkin.milk_sound(), -7.0, 0.15, g.position)
		on_event("milk")


func _goat_at(p: Vector3, r: float) -> Goat:
	var best: Goat = null
	var bd := r
	for g in goats:
		var d := flat_dist(g.position, p)
		if d < bd:
			bd = d
			best = g
	return best


func _screen_to_ground(screen: Vector2) -> Vector3:
	var from := camera.project_ray_origin(screen)
	var dir := camera.project_ray_normal(screen)
	if abs(dir.y) < 0.001:
		return Vector3(9999, 0, 9999)
	return from + dir * ((1.0 - from.y) / dir.y)


## Après le tutoriel : un seul bandeau, pour montrer l'Atelier quand il vient d'ouvrir.
func _update_goal_hint(_delta: float) -> void:
	if Game.tut < TUT.size() or Game.perf_mode:
		return
	if workshop_to_show():
		ui.set_hint(WORKSHOP_TUT)
	elif ui.hint_panel.visible:
		ui.set_hint("")


## Dernière étape du tutoriel : l'Atelier est ouvert mais le joueur n'y est pas encore allé.
func workshop_to_show() -> bool:
	return Game.tut >= TUT.size() and "upgrades" in Game.menus_new


## Après la campagne : ce qu'il manque pour le prochain voyage (le moins cher des mondes pas encore ouverts).
func _trip_hint() -> String:
	var next := ""
	for w in Game.PORTAL_WORLDS:
		if Game.playable(w) and not w in Game.portals_open and (next == "" or Game.WORLD_PRICES[w] < Game.WORLD_PRICES[next]):
			next = w
	if next == "":
		if Game.waiting_worlds():
			return "Les prochains mondes arrivent bientôt"
		return "Tous les mondes sont ouverts ! Le portail t'y emmène quand tu veux"
	for c in Campaign.trip_checks(next):
		if not c[1]:
			return "Prépare ton voyage : %s%s" % [String(c[0]).to_lower(), ("  (" + String(c[2]) + ")") if c[2] != "" else ""]
	return "Prêt pour le voyage ! Entre dans le portail magique"


func _tappables() -> Array:
	var out: Array = [grill, mill]
	if planche != null:
		out.append(planche)
	if planche_frites != null:
		out.append(planche_frites)
	if fishing != null:
		out.append(fishing)
	out.append_array(plots)
	out.append_array(red_mushrooms)
	if gnome != null:
		out.append(gnome)
	return out


func _spawn_runner(announce: bool) -> void:
	if runner2 != null:
		return
	var r := Runner.new()
	r.main = self
	r.position = Vector3(1.0, 0, -5.0) if runner == null else Vector3(13.8, 0, 2.0)
	add_child(r)
	if runner == null:
		runner = r
	else:
		runner2 = r
		r.east_only = true
	r.staff_id = "runner" if r == runner else "runner2"
	if announce:
		Models.puff(self, r.position + Vector3(0, 1, 0))
		float_text("Nouveau livreur !", r.position + Vector3(0, 3, 0), Color("9fffa0"))


func helpers() -> Array:
	var out: Array = []
	for h in [employee, runner, runner2]:
		if h != null:
			out.append(h)
	return out


func _apply_grill_level() -> void:
	grill.max_slots = 1 + int(Game.has("grill2")) + int(Game.has("grill3"))


func _spawn_cashier(announce: bool) -> void:
	if cashier != null:
		return
	cashier = Node3D.new()
	var model := KayModel.new("Knight")
	model.add_cap(Color("f2a33a"))
	model.add_apron(Color("f4f1ea"))
	cashier.add_child(model)
	cashier.position = World.TRUCK_POS + Vector3(0.9, 0.85, 0.65)
	add_child(cashier)
	cashier_zzz = Models.label(cashier, "Zzz", Vector3(0.3, 2.0, 0), 44, Color("cfe3ff"))
	cashier_zzz.visible = false
	if announce:
		Models.puff(self, cashier.position + Vector3(0, 1, 0))
		float_text("Nouveau vendeur !", cashier.position + Vector3(0, 2.8, 0), Color("9fffa0"))


## Le chef peut entrer dans le camion : il monte sur le plancher et le toit s'efface.
func _update_truck(delta: float) -> void:
	var p2 := Vector2(player.position.x, player.position.z)
	# Guidage doux vers le milieu de la porte, seulement si on marche vers elle (ou qu'on en sort).
	# Sans ça, longer le camion devant la porte retenait le chef sur place.
	var tz := World.TRUCK_POS.z
	if p2.x > 2.0 and p2.x < 4.4 and abs(p2.y - tz) < 1.3 and player.moving and absf(walk_input.x) > absf(walk_input.y):
		player.position.z = lerp(player.position.z, tz, 1.0 - exp(-6.0 * delta))
		p2.y = player.position.z
	in_truck = World.TRUCK_INSIDE.has_point(p2)
	var on_step: bool = p2.x > 2.5 and p2.x < 3.4 and abs(p2.y - World.TRUCK_POS.z) < 0.8
	var target_y: float = 0.85 if in_truck else (0.45 if on_step else 0.0)
	player.position.y = lerp(player.position.y, target_y, 1.0 - exp(-18.0 * delta))
	for h in helpers():
		if h == null or h.asleep:     # un dormeur garde sa hauteur (hamac)
			continue
		var e2 := Vector2(h.position.x, h.position.z)
		var e_y: float = 0.85 if World.TRUCK_INSIDE.has_point(e2) else (0.45 if e2.x > 2.5 and e2.x < 3.4 and abs(e2.y - tz) < 0.8 else 0.0)
		h.position.y = lerp(h.position.y, e_y, 1.0 - exp(-18.0 * delta))
	truck_roof.visible = not in_truck
	# Toit du barnum : caché quand le chef passe dessous (comme le camion)
	barnum_roof.visible = not Rect2(World.BARNUM_POS.x - 3.1, World.BARNUM_POS.z - 2.3, 6.2, 4.6).has_point(p2)


func _spawn_employee(announce: bool) -> void:
	if employee != null:
		return
	employee = Employee.new()
	employee.main = self
	employee.position = Vector3(3.4, 0, 2.0)
	add_child(employee)
	if announce:
		Models.puff(self, employee.position + Vector3(0, 1, 0))
		float_text("Nouveau commis !", employee.position + Vector3(0, 3, 0), Color("9fffa0"))


func _show_offline() -> void:
	_update_staff(true)
	var secs := int(min(Game.offline_seconds, Game.OFFLINE_MAX))
	var h := secs / 3600
	var m := (secs % 3600) / 60
	var dur := ("%d h %02d" % [h, m]) if h > 0 else ("%d min" % m)
	var txt := "Pendant ton absence (%s), ton équipe a gagné %s $." % [dur, GameUI.fmt(Game.offline_gain)]
	if not Staff.resting().is_empty():
		txt += "\n\nTon équipe a fini son heure de travail et se repose : va la payer au COIN REPOS (en haut à gauche, après la terrasse)."
	var gain := Game.offline_gain
	if gain > 0 and Monet.ads_left() > 0 and Ads.enabled():
		ui.show_popup("Bon retour, chef !", txt, "▶  +%s $ en regardant une pub" % GameUI.fmt(gain), func() -> void:
			Ads.show_rewarded(func() -> void:
				Game.add_money(gain)
				Sfx.play("coin")
				ui.toast("+%s $ : gains doublés !" % GameUI.fmt(gain))))
	else:
		ui.show_popup("Bon retour, chef !", txt)


# ------------------------------------------------------------------ toucher

func _unhandled_input(event: InputEvent) -> void:
	if ui == null or ui.blocking():
		touching = false
		joy_vec = Vector2.ZERO
		return
	# Seulement l'appui : un doigt relâché sur un bouton doit toujours arrêter le joystick
	if event is InputEventScreenTouch and event.pressed and ui.over_button((event as InputEventScreenTouch).position):
		return
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.index != 0:
			return
		if e.pressed:
			touching = true
			joy_active = false
			touch_start = e.position
			touch_time = 0.0
			joy_vec = Vector2.ZERO
		else:
			if touching and not joy_active and touch_time < 0.4:
				_handle_tap(e.position)
			elif touching and touch_time < GRILL_TAP_TIME and e.position.distance_to(touch_start) < GRILL_TAP_SLIDE and _grill_screen_hit(touch_start):
				_tap_target(grill)     # doigt qui a un peu glissé ou traîné sur le grill : c'est bien un appui
			touching = false
			joy_active = false
			joy_vec = Vector2.ZERO
			ui.joy_hide()
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index != 0 or not touching:
			return
		var off := d.position - touch_start
		if not joy_active and off.length() > 18.0:
			joy_active = true
		if joy_active:
			var max_r := 105.0
			var lim := off.limit_length(max_r)
			joy_vec = lim / max_r
			ui.joy_show(touch_start, touch_start + lim)
	elif event is InputEventKey and event.pressed and OS.has_feature("pc"):
		var k := event as InputEventKey
		if k.keycode == KEY_F9:
			Game.add_money(100)
		elif k.keycode == KEY_F12:
			Game.reset_save()
			get_tree().reload_current_scene()
		elif k.keycode == KEY_SPACE and not k.echo:
			_tap_nearest()


func _handle_tap(screen: Vector2) -> void:
	var hit := _screen_to_ground(screen)
	if _poster_screen_hit(screen):
		open_recipes()
		return
	if seasons != null and seasons.tap(screen):
		return
	if flat_dist(WORKSHOP_POS, hit) < 1.0 or _board_screen_hit(screen, WORKSHOP_POS):
		open_workshop()
		return
	if flat_dist(BOARD_POS, hit) < 1.1 or _board_screen_hit(screen, BOARD_POS):
		open_board()
		return
	for g in goats:
		if flat_dist(g.position, hit) < 1.1:
			Sfx.play(WorldSkin.milk_sound(), -4.0, 0.12, g.position)
			ui.toast("Reste appuyé sur la chèvre !")
			return
	if _grill_screen_hit(screen):
		_tap_target(grill)
		return
	var here := _pad_here()
	if here != null and flat_dist(here.position, hit) < UnlockPad.TRIGGER:
		_pay_pad_now(here)
		return
	var best: Node3D = null
	var best_d := 999.0
	for c in cows:
		var d := flat_dist(c.position, hit)
		if c.alive and d < 1.4 and d < best_d:
			best = c
			best_d = d
	for st in _tappables():
		var d := flat_dist(st.position, hit)
		if d < st.tap_radius and d < best_d:
			best = st
			best_d = d
	for h in helpers():
		if h != null and h.asleep and flat_dist(h.position, hit) < 1.2:
			h.wake()
			return
	if best != null:
		_tap_target(best)
	elif here != null and _pad_screen_hit(screen, here):
		_pay_pad_now(here)


## Le rond d'achat sur lequel se tient le chef (null sinon).
func _pad_here() -> UnlockPad:
	for p: UnlockPad in pads.values():
		if flat_dist(p.position, player.position) <= UnlockPad.TRIGGER:
			return p
	return null


## Appui sur le rond : on paie sans attendre (même pour un 2e achat au même endroit).
func _pay_pad_now(pad: UnlockPad) -> void:
	pad.armed = true
	pad_still = UnlockPad.DWELL


## Le chef est debout sur le rond et le cache : un appui sur lui ou sur le prix compte aussi.
func _pad_screen_hit(screen: Vector2, pad: UnlockPad) -> bool:
	var low := camera.unproject_position(pad.position)
	var high := camera.unproject_position(pad.position + Vector3(0, 1.8, 0))
	var half := absf(camera.unproject_position(pad.position + Vector3(UnlockPad.R, 0, 0)).x - low.x)
	return Rect2(low.x - half, high.y, half * 2.0, low.y - high.y).has_point(screen)


## Le panneau est haut : on accepte aussi un appui sur son dessin à l'écran.
func _board_screen_hit(screen: Vector2, at: Vector3) -> bool:
	var top := at + Vector3(0, 1.0, 0)
	if camera.is_position_behind(top):
		return false
	return camera.unproject_position(top).distance_to(screen) < 50.0


## Quand il faut retourner, la viande ET le texte au-dessus se touchent, avec une marge pour le doigt :
## ils sont en hauteur, un appui dessus tomberait sinon sur le sol derrière le grill.
func _grill_screen_hit(screen: Vector2) -> bool:
	if grill == null or not grill.can_tap() or flat_dist(grill.position, player.position) > TAP_RANGE:
		return false
	var low := camera.unproject_position(grill.position + Vector3(0, 0.5, 0))
	var high := camera.unproject_position(grill.position + Vector3(0, 2.2, 0))
	var side := camera.unproject_position(grill.position + Vector3(0.75, 1.0, 0))
	var half := absf(side.x - low.x) + GRILL_TAP_MARGIN
	return Rect2(low.x - half, high.y - GRILL_TAP_MARGIN, half * 2.0, low.y - high.y + GRILL_TAP_MARGIN * 2.0).has_point(screen)


## Le panneau-ardoise ouvre le menu du jeu (de loin aussi : pas besoin de marcher jusqu'à lui).
func open_board() -> void:
	if not GameMenu.any_unlocked():
		ui.toast("Le menu s'ouvre après le tutoriel")
		return
	Sfx.play("pop")
	on_event("board")
	ui.menu.open_board()
	board_mark.visible = false


## Panneau ATELIER : les améliorations (vache en plus, sac plus grand…), dès que la boutique est ouverte.
func open_workshop() -> void:
	if not GameMenu.tab_unlocked("shop"):
		ui.toast("L'Atelier ouvre au niveau %d" % int(GameMenu.UNLOCK_LEVEL["shop"]))
		return
	Sfx.play("pop")
	ui.menu.open("upgrades")
	workshop_mark.visible = false


func _build_workshop() -> void:
	var n := Node3D.new()
	n.name = "Workshop"
	n.position = WORKSHOP_POS
	n.rotation.y = -0.22
	add_child(n)
	var wood := Models.WOOD
	var blue := Color("3f7fb8")
	for x: float in [-0.62, 0.62]:
		Models.box(n, Vector3(0.12, 1.75, 0.12), wood, Vector3(x, 0.87, 0))
	Models.box(n, Vector3(1.5, 0.95, 0.1), wood.darkened(0.12), Vector3(0, 1.16, 0.02))
	Models.box(n, Vector3(1.36, 0.81, 0.06), blue, Vector3(0, 1.16, 0.06))
	# petit auvent rayé
	for i in 5:
		Models.box(n, Vector3(0.33, 0.06, 0.5), Color("fff6e6") if i % 2 == 1 else Color("e8a33c"), Vector3(-0.66 + i * 0.33, 1.79, 0.14), Vector3(16, 0, 0))
	# grosse flèche « + » dorée : améliorer
	var gold := Color("ffd23f")
	Models.box(n, Vector3(0.12, 0.24, 0.05), gold, Vector3(0, 0.93, 0.11))
	Models.cyl(n, 0.2, 0.22, gold, Vector3(0, 1.14, 0.11), Vector3.ZERO, 0.0, 4).scale = Vector3(1, 1, 0.25)
	# clé plate et marteau de chaque côté
	Models.box(n, Vector3(0.06, 0.3, 0.04), Color("d6dde4"), Vector3(-0.42, 1.0, 0.11), Vector3(0, 0, 28))
	Models.cyl(n, 0.09, 0.04, Color("d6dde4"), Vector3(-0.5, 1.15, 0.11), Vector3(90, 0, 0), -1.0, 6)
	Models.box(n, Vector3(0.05, 0.3, 0.04), Color("c98a4b"), Vector3(0.42, 1.0, 0.11), Vector3(0, 0, -28))
	Models.box(n, Vector3(0.22, 0.1, 0.07), Color("8b96a3"), Vector3(0.49, 1.14, 0.12), Vector3(0, 0, -28))
	# caisse à outils au pied
	Models.box(n, Vector3(0.42, 0.22, 0.24), Color("d8443c"), Vector3(0.2, 0.11, 0.3))
	Models.box(n, Vector3(0.3, 0.04, 0.05), Color("5a5f66"), Vector3(0.2, 0.3, 0.3))
	Models.gloss(n)
	Models.merge_parts(n)
	Models.label(n, "ATELIER", Vector3(0, 2.2, 0), 40)
	workshop_mark = Models.label(self, "!", WORKSHOP_POS + Vector3(0, 3.2, 0), 260, Color("ffd23f"))
	workshop_mark.outline_size = 30
	workshop_mark.visible = false
	obstacles.append(Rect2(WORKSHOP_POS.x - 0.8, WORKSHOP_POS.z - 0.25, 1.6, 0.75))


func _tap_nearest() -> void:
	var best: Node3D = null
	var best_d := TAP_RANGE
	for c in cows:
		var d := flat_dist(c.position, player.position)
		if c.alive and d < best_d:
			best = c
			best_d = d
	for st in _tappables():
		if st != grill and st != mill and not st.can_tap():
			continue
		var d := flat_dist(st.position, player.position)
		if d < best_d:
			best = st
			best_d = d
	if best != null:
		_tap_target(best)


func _tap_target(target: Node3D) -> void:
	if flat_dist(target.position, player.position) > TAP_RANGE:
		ui.toast("Approche-toi !")
		return
	if target is Cow:
		var cow := target as Cow
		var pos := cow.position
		if count_pickups_type("raw_steak") >= Station.OUT_MAX:
			ui.toast("Ramasse d'abord tes steaks !")
			return
		Game.add_stat("cow_tap")
		# Un son à CHAQUE tape (avant : seulement 3 fois sur 10, on croyait à un bug)
		Sfx.play(WorldSkin.animal_sound(), -5.0, 0.15)
		if cow.hit():
			Models.puff(self, pos + Vector3(0, 0.9, 0))
			spawn_pickup("raw_steak", pos + Vector3(0, 1.0, 0), pos + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3)))
	elif target is Station:
		var st := target as Station
		if st.can_tap():
			st.on_tap()
		elif st == grill:
			ui.toast("Pose un steak cru sur le grill")
		elif st == mill:
			ui.toast("Il faut du blé !")
		elif st == planche:
			ui.toast("Pose des légumes ou des champignons" if planche.only.size() > 1 else "Ici, on coupe seulement le cacao")
		elif st == planche_frites:
			ui.toast("Pose des patates ici" if planche_frites.only.size() == 1 else "Pose tes fruits ici")
		elif st is BigMushroom:
			Sfx.play("rustle", -6.0, 0.15)
		elif st is GardenPlot:
			ui.toast("Ça pousse... Marche dessus quand c'est mûr")


# ------------------------------------------------------------------ tutoriel

func on_event(e: String) -> void:
	if Game.tut < TUT.size() and TUT[Game.tut][1] == e:
		Game.tut += 1
		_update_hint()
		if Game.tut >= TUT.size():
			ui.toast("Bravo chef !")


func _update_hint() -> void:
	if Game.tut < TUT.size():
		ui.set_hint(TUT[Game.tut][0])
	else:
		ui.set_hint("")


func _tut_target() -> Variant:
	match Game.tut:
		0:
			var best: Variant = null
			var bd := 999.0
			for c in cows:
				if c.alive and flat_dist(c.position, player.position) < bd:
					bd = flat_dist(c.position, player.position)
					best = c.position
			return best
		1, 2:
			return grill.position
		3:
			return grill.zone
		4:
			var w := nearest_ripe_wheat(player.position)
			return w.position if w != null else World.FIELD_ORIGIN
		5:
			return mill.position
		6:
			return oven.zone
		7:
			return counter.zone
		8:
			return counter.serve_spot
		9:
			for id in pads.keys():
				return (pads[id] as Node3D).position
		10:
			return BOARD_POS
	return WORKSHOP_POS if workshop_to_show() else null


func _update_arrow(_delta: float) -> void:
	_update_poster()
	if board_mark.visible:
		board_mark.position.y = 2.5 + abs(sin(time * 3.0)) * 0.3
	if workshop_mark.visible:
		workshop_mark.position.y = 3.2 + abs(sin(time * 3.0)) * 0.3
	var tgt: Variant = _tut_target()
	if tgt == null:
		arrow.visible = false
		return
	arrow.visible = true
	var p: Vector3 = tgt
	var h := 4.2 if workshop_to_show() else 2.6 if Game.tut in [0, 1, 2, 5, 10] else (3.0 if Game.tut in [7, 8] else 1.4)
	arrow.position = p + Vector3(0, h + abs(sin(time * 4.0)) * 0.35, 0)
	arrow.rotation.y += _delta * 2.0


# ------------------------------------------------------------------ utilitaires

func flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func nearest_ripe_wheat(from: Vector3) -> WheatPlant:
	var best: WheatPlant = null
	var bd := 999.0
	for w in wheat_plants:
		if w.ripe:
			var d := flat_dist(w.position, from)
			if d < bd:
				bd = d
				best = w
	return best


func count_pickups_near(at: Vector3, r: float) -> int:
	var n := 0
	for p in pickups:
		if flat_dist(p.position, at) < r:
			n += 1
	return n


func count_pickups_type(t: String) -> int:
	var n := 0
	for p in pickups:
		if p.type == t:
			n += 1
	return n


func has_pickup_near(t: String, at: Vector3, r: float) -> bool:
	for p in pickups:
		if p.type == t and flat_dist(p.position, at) < r:
			return true
	return false


# ------------------------------------------------------------------ chemins des employés

const NAV_CELL := 0.5
var _nav: AStarGrid2D
var _nav_key := 0


func _nav_ready() -> void:
	var key := obstacles.hash()
	if _nav != null and key == _nav_key:
		return
	_nav_key = key
	_nav = AStarGrid2D.new()
	_nav.region = Rect2i(0, 0, int(BOUNDS.size.x / NAV_CELL) + 1, int(BOUNDS.size.y / NAV_CELL) + 1)
	_nav.cell_size = Vector2.ONE * NAV_CELL
	_nav.offset = BOUNDS.position
	_nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_nav.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_nav.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_nav.update()
	# L'intérieur du camion est réservé au chef et au vendeur
	var walls: Array = obstacles.duplicate()
	walls.append(World.TRUCK_INSIDE)
	for w: Rect2 in walls:
		var g := w.grow(0.42)
		var a := ((g.position - BOUNDS.position) / NAV_CELL).ceil()
		var b := ((g.end - BOUNDS.position) / NAV_CELL).floor()
		for x in range(maxi(0, int(a.x)), mini(_nav.region.size.x - 1, int(b.x)) + 1):
			for y in range(maxi(0, int(a.y)), mini(_nav.region.size.y - 1, int(b.y)) + 1):
				_nav.set_point_solid(Vector2i(x, y))


func _nav_cell(p: Vector3) -> Vector2i:
	var c := Vector2i(((Vector2(p.x, p.z) - BOUNDS.position) / NAV_CELL).round())
	c = c.clamp(Vector2i.ZERO, _nav.region.size - Vector2i.ONE)
	if not _nav.is_point_solid(c):
		return c
	# Case occupée : la case libre la plus proche
	var best := c
	var bd := INF
	for r in range(1, 9):
		for x in range(-r, r + 1):
			for y in range(-r, r + 1):
				if maxi(absi(x), absi(y)) != r:
					continue
				var k := c + Vector2i(x, y)
				if _nav.is_in_boundsv(k) and not _nav.is_point_solid(k):
					var d := _nav.get_point_position(k).distance_to(Vector2(p.x, p.z))
					if d < bd:
						bd = d
						best = k
		if bd < INF:
			break
	return best


## Chemin qui contourne tous les obstacles (liste de points, sans le départ).
func find_path(from: Vector3, to: Vector3) -> Array[Vector3]:
	_nav_ready()
	var out: Array[Vector3] = []
	for q in _nav.get_point_path(_nav_cell(from), _nav_cell(to), true):
		out.append(Vector3(q.x, 0, q.y))
	return out


## Peut-on aller tout droit de a à b ?
func path_clear(a: Vector3, b: Vector3) -> bool:
	var a2 := Vector2(a.x, a.z)
	var b2 := Vector2(b.x, b.z)
	for o in obstacles:
		var g := o.grow(0.4)
		if g.has_point(b2) or _seg_hits(a2, b2, g):
			return false
	return not _seg_hits(a2, b2, World.TRUCK_INSIDE.grow(0.4))


func _seg_hits(a: Vector2, b: Vector2, g: Rect2) -> bool:
	var t0 := 0.0
	var t1 := 1.0
	var d := b - a
	for i in 2:
		if absf(d[i]) < 0.0001:
			if a[i] <= g.position[i] or a[i] >= g.end[i]:
				return false
			continue
		var u := (g.position[i] - a[i]) / d[i]
		var v := (g.end[i] - a[i]) / d[i]
		t0 = maxf(t0, minf(u, v))
		t1 = minf(t1, maxf(u, v))
	return t1 - t0 > 0.001


## Places encore libres au barnum pour cet ingrédient, en comptant ce que toute l'équipe apporte déjà.
func room_for(t: String) -> int:
	var n: int = Counter.cap() - counter.count(t)
	if counter.has_reserve():
		n += Counter.RESERVE - counter.in_reserve(t)
	for h in helpers():
		n -= h.count(t)
	return n


## Places que les EMPLOYÉS peuvent encore remplir : ils s'arrêtent à la moitié du barnum.
func staff_room(t: String) -> int:
	var n: int = int(ceil(Counter.cap() * Staff.share)) - counter.count(t)
	for h in helpers():
		n -= h.count(t)
	return mini(n, room_for(t))


## Cagette qui range cet ingrédient (null s'il n'y en a pas).
func crate_for(t: String) -> Crate:
	for cr in crates:
		if t in cr.types:
			return cr
	return null


func resolve_collision(pos: Vector3, r: float) -> Vector3:
	var p := Vector2(pos.x, pos.z)
	for rect in obstacles:
		var g := rect.grow(r)
		if g.has_point(p):
			var dl := p.x - g.position.x
			var dr := g.end.x - p.x
			var dt := p.y - g.position.y
			var db := g.end.y - p.y
			var m: float = min(min(dl, dr), min(dt, db))
			if m == dl:
				p.x = g.position.x
			elif m == dr:
				p.x = g.end.x
			elif m == dt:
				p.y = g.position.y
			else:
				p.y = g.end.y
	p.x = clamp(p.x, BOUNDS.position.x, BOUNDS.end.x)
	p.y = clamp(p.y, BOUNDS.position.y, BOUNDS.end.y)
	return Vector3(p.x, pos.y, p.y)


func spawn_pickup(t: String, from: Vector3, to: Vector3) -> void:
	var p := Pickup.new()
	p.type = t
	p.position = from
	add_child(p)
	pickups.append(p)
	var tw := p.create_tween()
	tw.tween_method(func(k: float) -> void:
		p.position = from.lerp(to, k) + Vector3(0, sin(k * PI) * 1.0, 0), 0.0, 1.0, 0.45)


func _fly_item(t: String, from: Vector3, to: Vector3) -> void:
	var n := Models.item(t)
	add_child(n)
	n.position = from
	var tw := n.create_tween()
	tw.tween_method(func(k: float) -> void:
		n.position = from.lerp(to, k) + Vector3(0, sin(k * PI) * 0.8, 0), 0.0, 1.0, 0.3)
	tw.tween_callback(n.queue_free)


func float_text(text: String, pos: Vector3, color: Color = Color.WHITE) -> void:
	var l := Models.label(self, text, pos, 52, color)
	var tw := l.create_tween().set_parallel(true)
	tw.tween_property(l, "position", pos + Vector3(0, 1.4, 0), 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(l, "modulate:a", 0.0, 1.1).set_delay(0.4)
	tw.chain().tween_callback(l.queue_free)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and ui != null:
		ui.go_back()


# ------------------------------------------------------------------ affiche MENU du camion
func _build_poster(truck: Node3D) -> void:
	poster = Node3D.new()
	poster.name = "MenuPoster"
	poster.position = POSTER_LOCAL
	poster.scale = Vector3.ONE * 1.12
	truck.add_child(poster)
	# Halo jaune derrière l'affiche (visible tant qu'une recette attend d'être achetée)
	poster_halo = StandardMaterial3D.new()
	poster_halo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	poster_halo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	poster_halo.albedo_color = Color(1.0, 0.86, 0.3, 0.0)
	var halo := Models.box(poster, Vector3(0.98, 1.2, 0.02), Color.WHITE, Vector3(0, 0, -0.01))
	halo.material_override = poster_halo
	Models.box(poster, Vector3(0.8, 1.02, 0.05), Models.WOOD, Vector3(0, 0, 0.02))
	poster_paper = StandardMaterial3D.new()
	poster_paper.albedo_color = Color("fff3d6")
	poster_paper.emission_enabled = true
	poster_paper.emission = Color("ffd23f")
	poster_paper.emission_energy_multiplier = 0.0
	var paper := Models.box(poster, Vector3(0.68, 0.9, 0.03), Color.WHITE, Vector3(0, 0, 0.05))
	paper.material_override = poster_paper
	var title := Models.label(poster, "MENU", Vector3(0, 0.3, 0.075), 26, Color("c0503a"))
	title.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	title.outline_size = 0
	title.pixel_size = 0.007
	if Game.world == "country":     # petit burger dessiné
		Models.ball(poster, 0.15, Color("f0a940"), Vector3(0, 0.04, 0.07), Vector3(1.0, 0.55, 0.3))
		Models.box(poster, Vector3(0.34, 0.04, 0.02), Color("6cc24a"), Vector3(0, -0.02, 0.075))
		Models.box(poster, Vector3(0.3, 0.06, 0.02), Color("6b3a1e"), Vector3(0, -0.07, 0.075))
		Models.box(poster, Vector3(0.3, 0.05, 0.02), Color("f0a940"), Vector3(0, -0.125, 0.075))
	elif Game.world == "beach":     # petit cocktail dessiné
		Models.box(poster, Vector3(0.2, 0.12, 0.02), Beach.PINK, Vector3(0, -0.09, 0.075))
		Models.box(poster, Vector3(0.24, 0.12, 0.02), Color("ff9a3a"), Vector3(0, 0.03, 0.075))
		Models.box(poster, Vector3(0.28, 0.025, 0.02), Color("8ad0ff"), Vector3(0, 0.1, 0.075))
		Models.box(poster, Vector3(0.03, 0.22, 0.02), Beach.TURQ, Vector3(0.09, 0.15, 0.07), Vector3(0, 0, -14))
		Models.ball(poster, 0.08, Beach.BANANA, Vector3(-0.13, 0.11, 0.08), Vector3(1.0, 1.0, 0.2))
	else:     # le plat du monde, aplati sur l'affiche (cocktail, taco, glace...)
		var dish := Models.item("burger")
		dish.position = Vector3(0, -0.15, 0.08)
		dish.scale = Vector3(0.62, 0.62, 0.16)
		poster.add_child(dish)
	for i in 2:
		Models.box(poster, Vector3(0.44 - i * 0.12, 0.025, 0.01), Color("8a6a4a"), Vector3(0, -0.22 - i * 0.08, 0.07))
	poster_mark = Models.label(poster, "!", Vector3(0.42, 0.55, 0.25), 150, Color("ffd23f"))
	poster_mark.outline_size = 24
	poster_mark.visible = false


func _poster_world() -> Vector3:
	return poster.global_position if poster != null else World.TRUCK_POS + POSTER_LOCAL


## Appui sur l'affiche (ou juste autour) à l'écran.
func _poster_screen_hit(screen: Vector2) -> bool:
	var c := _poster_world()
	if camera.is_position_behind(c):
		return false
	var a := camera.unproject_position(c + Vector3(-0.4, 0.5, 0))
	var b := camera.unproject_position(c + Vector3(0.4, -0.5, 0))
	var r := Rect2(a, Vector2.ZERO).expand(b).grow(36.0)   # petite affiche : zone d'appui généreuse
	return r.has_point(screen)


func open_recipes() -> void:
	if not GameMenu.tab_unlocked("recipes"):
		ui.toast("Le menu s'ouvre après le tutoriel")
		return
	Sfx.play("pop")
	ui.menu.open("recipes")


func _update_poster() -> void:
	if poster == null:
		return
	var waiting := GameMenu.tab_unlocked("recipes") and Levels.count_buyable() > 0
	poster_mark.visible = waiting and "recipes" in Game.menus_new
	if poster_mark.visible:
		poster_mark.position.y = 0.55 + abs(sin(time * 3.0)) * 0.12
	var pulse := 0.5 + 0.5 * sin(time * 2.6)
	poster_paper.emission_energy_multiplier = (0.15 + 0.25 * pulse) if waiting else 0.0
	poster_halo.albedo_color.a = (0.35 + 0.3 * pulse) if waiting else 0.0
