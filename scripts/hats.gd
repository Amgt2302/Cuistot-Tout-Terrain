class_name Hats
extends RefCounted
## Chapeaux du chef : la toque, puis un chapeau secret par monde (trouvé grâce à l'easter egg du monde).
## Les chapeaux sont communs à tous les mondes.

const LIST := [
	{"id": "toque", "name": "Toque du chef", "hint": "Le chapeau de départ"},
	{"id": "straw", "name": "Chapeau de paille", "hint": "Secret de la Campagne : un petit gnome se cache..."},
	{"id": "pirate", "name": "Bouée de plage", "hint": "Secret de la Plage : une bouteille à la mer..."},
	{"id": "sombrero", "name": "Sombrero", "hint": "Secret du Désert : un cactus qui s'ennuie..."},
	{"id": "beanie", "name": "Bonnet à pompon", "hint": "Secret de l'Arctique : un bonhomme de neige..."},
	{"id": "hachimaki", "name": "Bandeau de cuisinier", "hint": "Secret du Japon : un chat porte-bonheur..."},
	{"id": "boater", "name": "Canotier de gondolier", "hint": "Secret de la Ville : un gnome italien..."},
	{"id": "santa", "name": "Bonnet de Père Noël", "hint": "Fête de Noël : parle au Père Noël près du sapin..."},
	{"id": "witch", "name": "Chapeau de sorcière", "hint": "Halloween : une énorme citrouille près de la terrasse..."},
]

## Chapeau donné par le secret de chaque monde.
const BY_WORLD := {"country": "straw", "beach": "pirate", "desert": "sombrero", "arctic": "beanie", "japan": "hachimaki", "city": "boater"}


static func info(id: String) -> Dictionary:
	for h in LIST:
		if h["id"] == id:
			return h
	return LIST[0]


static func owned(id: String) -> bool:
	return id in Game.hats


## Donne un chapeau (fêtes) et le met. Renvoie true si c'est nouveau.
static func give(id: String) -> bool:
	if owned(id):
		return false
	Game.hats.append(id)
	Game.hat = id
	Game.save_meta()
	return true


## Donne le chapeau du monde courant. Renvoie true si c'est nouveau.
static func give_world_hat() -> bool:
	var id: String = BY_WORLD.get(Game.world, "")
	if id == "" or owned(id):
		return false
	Game.hats.append(id)
	Game.hat = id
	Game.save_meta()
	return true
