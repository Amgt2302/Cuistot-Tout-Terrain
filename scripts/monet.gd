class_name Monet
extends RefCounted
## Monétisation, toujours volontaire (jamais de pub forcée) :
## - Crédits : gagnés en jouant (pubs facultatives, niveaux). Aucun achat en vrai argent. Ils servent aux boosts et aux coups de pouce.
## - Boosts : ×3 ou ×2 long avec des crédits (les pubs donnent des crédits, plus de boost gratuit direct).
## Tout est commun à tous les mondes.

const CREDIT_BOOSTS := [
	{"id": "x3", "mult": 3, "secs": 180, "cost": 15, "title": "Boost ×3", "desc": "Tous les gains ×3 pendant 3 min"},
	{"id": "x2long", "mult": 2, "secs": 900, "cost": 20, "title": "Boost ×2 long", "desc": "Tous les gains ×2 pendant 15 min"},
]
const AD_CREDITS := 3
const ADS_PER_DAY := 15
const LEVEL_CREDITS := 5
const MAX_BOOST_SECS := 1800.0
## Adresse de ta politique de confidentialité une fois en ligne (obligatoire sur le Play Store).
const PRIVACY_URL := "https://sites.google.com/view/cuistottout-terrain"



static func now() -> float:
	return Time.get_unix_time_from_system()


## Temps de boost restant, en secondes de JEU : il ne s'écoule que pendant qu'on joue.
## Changer l'horloge du téléphone ne change donc rien (pas de triche) et le joueur ne perd rien en fermant le jeu.
static func boost_left() -> float:
	return max(0.0, Game.boost_secs)


static func boost_mult() -> int:
	return Game.boost_mult if boost_left() > 0.0 else 1


## Multiplicateur des gains de vente.
static func mult() -> int:
	return boost_mult()


## Peut-on lancer ce boost ? Un boost différent déjà en cours bloque (sinon il serait perdu),
## et le cumul est plafonné à MAX_BOOST_SECS.
static func can_boost(m: int, secs: float) -> String:
	if boost_left() > 0.0 and Game.boost_mult != m:
		return "Un boost ×%d est déjà en cours" % Game.boost_mult
	if boost_left() + secs > MAX_BOOST_SECS + 1.0:
		return "Boost déjà au maximum (%d min)" % int(MAX_BOOST_SECS / 60)
	return ""


static func start_boost(m: int, secs: float) -> bool:
	if can_boost(m, secs) != "":
		return false
	Game.boost_mult = m
	Game.boost_secs = boost_left() + secs
	Game.save_meta()
	return true


static func tick(delta: float) -> void:
	if Game.boost_secs > 0.0:
		Game.boost_secs = max(0.0, Game.boost_secs - delta)


static func _today() -> String:
	return Time.get_date_string_from_system()


## Le compteur du jour ne se remet à zéro que si la date AVANCE (reculer l'horloge ne redonne pas de pubs).
static func _new_day() -> bool:
	return _today() > Game.ads_day


static func ads_left() -> int:
	if _new_day():
		return ADS_PER_DAY
	return max(0, ADS_PER_DAY - Game.ads_count)


static func count_ad() -> void:
	if _new_day():
		Game.ads_day = _today()
		Game.ads_count = 0
	Game.ads_count += 1
	Game.save_meta()


static func spend(cost: int) -> bool:
	if Game.credits < cost:
		return false
	Game.credits -= cost
	Game.save_meta()
	return true


static func add_credits(n: int) -> void:
	Game.credits += n
	Game.save_meta()


## Coup de pouce : des crédits contre de l'argent du monde (grandit avec le niveau,
## mais reste petit à côté des gains de la campagne : niv. 1 = 140 $, niv. 3 = 300 $, niv. 10 = 2 100 $).
static func cash_amount() -> int:
	var l := Levels.level()
	return 120 + 20 * l * l


static func fmt_time(secs: float) -> String:
	var s := int(ceil(secs))
	return "%d:%02d" % [s / 60, s % 60]
