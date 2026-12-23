extends Node
## Pubs récompensées (autoload « Ads »). Toujours volontaires, jamais imposées.
## Sur Android avec le module AdMob : consentement RGPD (UMP), puis vraies pubs Google.
## Version publique : vraies pubs AdMob. Bêta (BETA_TEST_ADS) et APK de test (debug) : pubs de test Google.
## Sur PC et en test automatique : une fausse pub de 5 s pour essayer le parcours.

signal finished(rewarded: bool)

## Attente maximale du chargement, puis de l'ouverture d'une pub (secondes).
const LOAD_WAIT := 8.0
const OPEN_WAIT := 12.0
## Âge maximal d'une pub gardée en réserve (Google la refuse après 1 h).
const AD_MAX_AGE_MS := 50 * 60 * 1000

## Bloc « Bonus video » de ton compte AdMob (appli Cuistot Tout-Terrain).
const REWARDED_ID_REAL := "ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX"
## Bloc de TEST officiel de Google : utilisé par l'APK de test que tu installes toi-même,
## pour que tu ne regardes jamais tes propres vraies pubs (Google bloquerait le compte).
const REWARDED_ID_TEST := "ca-app-pub-3940256099942544/5224354917"
## BÊTA : tous les testeurs voient les pubs de TEST de Google (bonus donnés, rien de gagné, aucun risque
## pour le compte). À remettre sur false pour la sortie publique : tools/build_aab.ps1 pose la question.
const BETA_TEST_ADS := true
## Pubs de test : APK de debug et bêta. Vraies pubs : version publique.
var REWARDED_ID: String = REWARDED_ID_TEST if BETA_TEST_ADS or OS.is_debug_build() else REWARDED_ID_REAL

var _busy := false
var _on_reward: Callable
var _real := false
var _ready_ad: Object = null
var _loaded_at := 0         # une pub chargée se périme au bout d'une heure
var _show_failed := false
var _opened := false
var _loading := false
var _rewarded := false
var _fake_cancel := false
var _token := 0            # numéro de la pub en cours : chaque pub ne récompense qu'UNE fois
var _granted_token := -1


## Appli mise en arrière-plan pendant la fausse pub : annulée, pas de récompense.
## (Les vraies pubs Google ne donnent la récompense que si elles sont vues jusqu'au bout.)
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_fake_cancel = true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_real = OS.get_name() == "Android" and Engine.has_singleton("PoingGodotAdMob")
	if _real:
		_request_consent()


func is_busy() -> bool:
	return _busy


func available() -> bool:
	if _busy:
		return false
	if _real:
		if _ready_ad == null:
			_load()
		return _ready_ad != null
	# Sans le module (version finale sans pubs) : on cache les pubs ; en test, la fausse pub
	return OS.is_debug_build()


## Des pubs existent dans cette version (vraies, ou fausses en version de test).
func enabled() -> bool:
	return _real or OS.is_debug_build()


# ------------------------------------------------------------------ consentement + init

func _request_consent() -> void:
	var params := ConsentRequestParameters.new()
	UserMessagingPlatform.consent_information.update(params, func() -> void:
		# Seulement si le choix n'a pas encore été fait (sinon il s'afficherait à chaque lancement).
		# Pour changer d'avis : boutique > « Choix des pubs ».
		var st := UserMessagingPlatform.consent_information.get_consent_status()
		if st == ConsentInformation.ConsentStatus.REQUIRED and UserMessagingPlatform.consent_information.get_is_consent_form_available():
			UserMessagingPlatform.load_consent_form(func(form: ConsentForm) -> void:
				form.show(func(_e: FormError) -> void: _init_ads()),
				func(_e: FormError) -> void: _init_ads())
		else:
			_init_ads(),
		func(_e: FormError) -> void: _init_ads())


func _init_ads() -> void:
	var l := OnInitializationCompleteListener.new()
	l.on_initialization_complete = func(_s: InitializationStatus) -> void: _load()
	MobileAds.initialize(l)


## Google exige un accès au choix des pubs (Europe) : oui / non selon le pays du joueur.
func privacy_options_required() -> bool:
	return _real and UserMessagingPlatform.consent_information.get_privacy_options_requirement_status() == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED


func show_privacy_options() -> void:
	if _real:
		UserMessagingPlatform.show_privacy_options_form()


## Jette la pub en réserve si elle est trop vieille : elle refuserait de s'afficher.
func _drop_expired() -> void:
	if _ready_ad != null and Time.get_ticks_msec() - _loaded_at > AD_MAX_AGE_MS:
		(_ready_ad as RewardedAd).destroy()
		_ready_ad = null


func _load() -> void:
	if not _real or _loading or _ready_ad != null:
		return
	_loading = true
	var cb := RewardedAdLoadCallback.new()
	cb.on_ad_loaded = func(ad: RewardedAd) -> void:
		_loading = false
		_ready_ad = ad
		_loaded_at = Time.get_ticks_msec()
	cb.on_ad_failed_to_load = func(_e: LoadAdError) -> void:
		_loading = false
		get_tree().create_timer(30.0).timeout.connect(_load)
	RewardedAdLoader.new().load(REWARDED_ID, AdRequest.new(), cb)


# ------------------------------------------------------------------ affichage

## Montre une pub ; on_reward est appelé seulement si elle a été regardée jusqu'au bout.
func show_rewarded(on_reward: Callable) -> void:
	if _busy:
		return
	_on_reward = on_reward
	_show_failed = false
	if _real:
		_drop_expired()
		if _ready_ad == null:
			# Pas encore chargée : on attend un peu (le bouton est bloqué pendant ce temps)
			_busy = true
			_load()
			var t := 0.0
			while _ready_ad == null and t < LOAD_WAIT:
				_toast("Chargement de la pub…")
				await get_tree().create_timer(0.25, true, false, true).timeout
				t += 0.25
			_busy = false
			if _ready_ad == null:
				_toast("Aucune pub disponible pour l'instant (connexion ?). Réessaie plus tard.")
				finished.emit(false)
				return
		_busy = true
		_rewarded = false
		_opened = false
		_token += 1
		var tok := _token
		var ad: RewardedAd = _ready_ad
		_ready_ad = null
		# Vérification côté serveur (SSV) : Google appellera ton serveur avec cet identifiant
		# si tu configures une URL de rappel dans AdMob (voir PUBLICATION.md).
		var ssv := ServerSideVerificationOptions.new()
		ssv.user_id = Game.install_id
		ssv.custom_data = "ad%d" % tok
		ad.set_server_side_verification_options(ssv)
		Sfx.music_pause(true)
		var fs := FullScreenContentCallback.new()
		fs.on_ad_showed_full_screen_content = func() -> void: _opened = true
		fs.on_ad_dismissed_full_screen_content = func() -> void:
			ad.destroy()
			_close()
		fs.on_ad_failed_to_show_full_screen_content = func(_e: AdError) -> void:
			_show_failed = true
			ad.destroy()
			_close()
		ad.full_screen_content_callback = fs
		var rl := OnUserEarnedRewardListener.new()
		# Récompense UNIQUEMENT sur la confirmation officielle du SDK (« reward earned »),
		# jamais parce que la pub s'est ouverte ou fermée. Accordée tout de suite, une seule fois.
		rl.on_user_earned_reward = func(_item: RewardedItem) -> void:
			_rewarded = true
			_grant.call_deferred(tok)
		ad.show(rl)
		get_tree().create_timer(OPEN_WAIT, true, false, true).timeout.connect(_check_opened.bind(tok))
	elif OS.is_debug_build():
		_busy = true
		_rewarded = false
		_token += 1
		_fake_ad(_token)


## La pub n'a jamais répondu : on rend la main au joueur au lieu de bloquer le bouton pour toujours.
func _check_opened(tok: int) -> void:
	if tok == _token and _busy and not _opened and not _rewarded:
		_show_failed = true
		_close()


func _close() -> void:
	Sfx.music_pause(false)
	# Petit délai : certains SDK confirment la récompense juste APRÈS la fermeture
	get_tree().create_timer(0.6, true, false, true).timeout.connect(_finish)
	_load()


## Attribution idempotente : un même numéro de pub ne peut récompenser qu'une fois,
## même si le SDK envoie l'événement en double ou après la fermeture.
func _grant(tok: int) -> void:
	if tok != _token or tok == _granted_token:
		return
	_granted_token = tok
	Monet.count_ad()
	if _on_reward.is_valid():
		_on_reward.call()
	Game.save_game()


func _finish() -> void:
	_busy = false
	if not _rewarded:
		_toast("La pub n'a pas pu s'afficher. Réessaie dans un moment." if _show_failed else "Pub pas finie : pas de bonus")
	finished.emit(_rewarded)


func _toast(t: String) -> void:
	var main := get_tree().current_scene
	if main != null and main.get("ui") != null:
		main.ui.toast(t)


## Fausse pub (PC / version de test sans module) : écran plein, compte à rebours, puis récompense.
func _fake_ad(tok: int) -> void:
	Sfx.music_pause(true)
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.08, 0.12, 0.96)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(bg)
	var l := Label.new()
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 44)
	l.add_theme_color_override("font_color", Color.WHITE)
	layer.add_child(l)
	_fake_cancel = false
	var close := Button.new()
	close.text = "✕  Fermer (pas de bonus)"
	close.add_theme_font_size_override("font_size", 26)
	close.position = Vector2(20, 20)
	close.pressed.connect(func() -> void: _fake_cancel = true)
	layer.add_child(close)
	var secs := 0.5 if "--autotest" in OS.get_cmdline_user_args() else 5.0
	var t := secs
	while t > 0.0 and not _fake_cancel:
		l.text = "Publicité\n\n%d" % int(ceil(t))
		await get_tree().create_timer(0.25, true, false, true).timeout
		t -= 0.25
	layer.queue_free()
	Sfx.music_pause(false)
	_rewarded = not _fake_cancel
	if _rewarded:
		_grant(tok)
	_finish()
