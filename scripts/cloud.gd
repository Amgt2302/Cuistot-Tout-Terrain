extends Node
## Sauvegarde dans le compte Google (Play Jeux, « Parties sauvegardées »).
## Actif seulement quand le plugin Play Games Services est activé avec l'ID du jeu (voir PUBLICATION.md).
## Sans lui (PC, ou avant la configuration Play Console), tout est désactivé proprement.

signal changed
const SLOT := "burger_idle_partie"

var plugin: Object
var signed_in := false
var busy := false
var status := ""
## Vrai tant qu'on n'a pas vérifié si le compte contient une partie plus avancée
## (bloque l'envoi auto pour ne jamais écraser une vraie partie par une partie neuve).
var _probing := false
var _ready_to_sync := false
var _auto_t := 0.0
const AUTO_EVERY := 180.0
## Le module Google ne répond RIEN quand un envoi ou une lecture échoue (réseau coupé...) :
## passé ce délai on débloque et on réessaie, sinon plus aucune sauvegarde ne partirait.
const ANSWER_MAX := 25.0
const RETRY := 45.0
var _wait_t := 0.0
var _retry_t := 0.0
## Vrai seulement si le joueur a appuyé sur RÉCUPÉRER : une réponse en retard ne remplace jamais la partie.
var _manual_load := false
var _auto_send := false


func _ready() -> void:
	if OS.get_name() != "Android" or not Engine.has_singleton("GodotPlayGameServices"):
		return
	plugin = Engine.get_singleton("GodotPlayGameServices")
	plugin.initialize()
	plugin.userAuthenticated.connect(func(ok: bool) -> void:
		signed_in = ok
		status = "Connecté à Google Play Jeux" if ok else "Pas connecté (Google Play Jeux a refusé ou a été fermé)"
		changed.emit()
		if ok and not _ready_to_sync and not _probing:
			# Au lancement : récupère la partie du compte si elle est plus avancée (nouveau téléphone).
			_probe())
	plugin.gameSaved.connect(func(ok: bool, _n: String, _d: String) -> void:
		busy = false
		if ok:
			var now := Time.get_time_dict_from_system()
			status = ("Sauvegarde auto ✓ à %02d:%02d" if _auto_send else "Partie envoyée ✓ à %02d:%02d") % [now["hour"], now["minute"]]
		else:
			status = "Échec de l'envoi, réessaie plus tard"
		changed.emit())
	plugin.gameLoaded.connect(_on_loaded)
	if plugin.has_signal("conflictEmitted"):
		plugin.conflictEmitted.connect(func(_j: String) -> void:
			busy = false
			_probing = false
			_manual_load = false
			status = "Deux versions de ta partie trouvées : utilise ENVOYER ou RÉCUPÉRER"
			changed.emit())
	plugin.isAuthenticated()


## Le compte contient-il déjà une partie ? (réessaie tant que Google n'a pas répondu)
func _probe() -> void:
	_probing = true
	busy = true
	_wait_t = 0.0
	plugin.loadGame(SLOT, false)


func available() -> bool:
	return plugin != null


func sign_in() -> void:
	if plugin != null:
		status = "Connexion à Google Play Jeux..."
		changed.emit()
		plugin.signIn()


## Envoie toutes les sauvegardes (tous les mondes) dans un seul emplacement du compte Google.
func upload(auto := false) -> void:
	if plugin == null or busy or not signed_in or (auto and not _ready_to_sync):
		return
	Game.save_game()
	Game.save_meta()
	var files := {"meta": _read(Game.meta_path)}
	for w in Game.save_paths:
		files[w] = _read(Game.save_paths[w])
	busy = true
	_wait_t = 0.0
	_auto_send = auto
	if not auto:
		status = "Envoi en cours..."
		changed.emit()
	plugin.saveGame(SLOT, "Cuistot Tout-Terrain - niveau %d" % Levels.level(), JSON.stringify(files).to_utf8_buffer(), 0, Levels.level())


## Récupère la partie du compte Google (remplace celle du téléphone, après confirmation dans le menu).
func download() -> void:
	if plugin == null or busy:
		return
	busy = true
	_wait_t = 0.0
	_manual_load = true
	status = "Récupération en cours..."
	changed.emit()
	plugin.loadGame(SLOT, false)


func _process(delta: float) -> void:
	if plugin == null:
		return
	if busy:
		_wait_t += delta
		if _wait_t > ANSWER_MAX:
			busy = false
			_probing = false
			_manual_load = false
			_retry_t = RETRY
			status = "Google n'a pas répondu (connexion ?). Nouvel essai automatique."
			changed.emit()
		return
	if _retry_t > 0.0:
		_retry_t -= delta
		if _retry_t <= 0.0 and signed_in:
			if _ready_to_sync:
				upload(true)
			else:
				_probe()
		return
	if not _ready_to_sync:
		return
	_auto_t += delta
	if _auto_t >= AUTO_EVERY:
		_auto_t = 0.0
		upload(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if _ready_to_sync:
			upload(true)


## Niveau de la partie du compte (0 si inconnu).
static func cloud_level(d: Dictionary) -> int:
	var m: Variant = d.get("metadata", {})
	return int((m as Dictionary).get("progressValue", 0)) if typeof(m) == TYPE_DICTIONARY else 0


func _on_loaded(json: String) -> void:
	busy = false
	var d: Variant = JSON.parse_string(json)
	if _probing:
		_probing = false
		_ready_to_sync = true
		if typeof(d) == TYPE_DICTIONARY and (d as Dictionary).has("content") and cloud_level(d) > Levels.level():
			_apply(d, "Partie retrouvée dans ton compte Google ✓")
		else:
			upload(true)
		return
	if not _manual_load:
		return     # réponse arrivée trop tard : on ne touche pas à la partie en cours
	_manual_load = false
	if typeof(d) != TYPE_DICTIONARY or not (d as Dictionary).has("content"):
		status = "Aucune partie trouvée dans ton compte Google"
		changed.emit()
		return
	_apply(d, "Partie récupérée ✓")


func _apply(d: Dictionary, ok_text: String) -> void:
	var files: Variant = JSON.parse_string(PackedByteArray(d["content"]).get_string_from_utf8())
	if typeof(files) != TYPE_DICTIONARY or String(files.get("meta", "")) == "":
		status = "Sauvegarde illisible"
		changed.emit()
		return
	_write(Game.meta_path, files["meta"])
	for w in Game.save_paths:
		if String(files.get(w, "")) != "":
			_write(Game.save_paths[w], files[w])
	status = ok_text
	changed.emit()
	Game._load_meta()
	Game.load_game()
	get_tree().reload_current_scene()


func _read(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
