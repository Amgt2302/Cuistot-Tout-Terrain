class_name Dev
extends RefCounted
## Pont vers les outils de développement (triche, tests, FPS). Le dossier scripts/dev n'est PAS dans la
## version publique : là, enabled() renvoie toujours faux et rien n'est chargé.

const TOOLS := "res://scripts/dev/dev_tools.gd"


static func enabled() -> bool:
	return OS.is_debug_build() and ResourceLoader.exists(TOOLS)


## Triches, FPS et test de performance visibles ? « --public » montre le jeu exactement comme les joueurs le voient.
static func cheats() -> bool:
	return enabled() and not "--public" in OS.get_cmdline_user_args()


static func fill_menu(menu: GameMenu) -> void:
	load(TOOLS).fill_menu(menu)


## Avant la construction du monde : partie neuve pour les tests, tout débloqué pour la performance.
static func prepare(main: Node) -> void:
	load(TOOLS).prepare(main)


static func attach(main: Node) -> void:
	load(TOOLS).attach(main)
