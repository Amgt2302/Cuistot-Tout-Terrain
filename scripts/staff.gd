class_name Staff
extends RefCounted
## Salaires de l'équipe : chaque employé travaille le temps payé (temps réel, jeu fermé compris),
## puis il part se reposer au coin repos (hamacs et tapis, en haut à gauche).
## Sur la zone « PAYER L'ÉQUIPE », on choisit qui on paye et pour combien de temps (10, 20, 30 min ou 1 h).

const HOUR := 3600.0
## On peut repayer quand il reste moins de 30 min : au plus 1 h 30 d'avance.
const RENEW_BEFORE := 1800.0
## Durées qu'on peut payer d'un coup (en secondes).
const DURATIONS := [600.0, 1200.0, 1800.0, 3600.0]
## Au plus 2 h d'avance pour un employé.
const MAX_AHEAD := 7200.0
const IDS := ["employee", "cashier", "runner", "runner2", "rancher"]
const NAMES := {"employee": "commis", "cashier": "vendeur", "runner": "livreur", "runner2": "2e livreur", "rancher": "éleveur"}
static var base := {"employee": 50, "cashier": 80, "runner": 100, "runner2": 100, "rancher": 140}
## Part du barnum que les employés remplissent, par ingrédient. Le reste (et les frigos) est pour le chef.
static var share := 0.5
## Hausse du salaire à chaque niveau du chef.
static var growth := 0.10

## Décalage de l'horloge (tests et triche de debug uniquement).
static var skip: float = 0.0


static func now() -> float:
	return Time.get_unix_time_from_system() + skip


static func hired() -> Array:
	return IDS.filter(func(id: String) -> bool: return Game.has(id))


## Nouvel employé (ou ancienne partie sans salaire) : la première heure est offerte.
static func ensure(id: String) -> void:
	if not Game.paid.has(id):
		Game.paid[id] = now() + HOUR


static func active(id: String) -> bool:
	return Game.has(id) and float(Game.paid.get(id, 0.0)) > now()


static func left(id: String) -> float:
	return max(0.0, float(Game.paid.get(id, 0.0)) - now())


static func resting() -> Array:
	return hired().filter(func(id: String) -> bool: return not active(id))


static func wage(id: String) -> int:
	var w: float = float(base.get(id, 200)) * (1.0 + growth * (Levels.level() - 1))
	return int(round(w / 10.0)) * 10


## Ceux qu'on peut payer maintenant (au repos ou bientôt).
static func payable() -> Array:
	return hired().filter(func(id: String) -> bool: return left(id) < RENEW_BEFORE)


static func bill() -> int:
	var n := 0
	for id in payable():
		n += wage(id)
	return n


## Prix de « secs » secondes de travail (arrondi à 10 $, au moins 10 $).
static func price(id: String, secs: float) -> int:
	return max(10, int(round(wage(id) * secs / HOUR / 10.0)) * 10)


## On peut lui payer « secs » de plus sans dépasser 2 h d'avance ?
static func can_pay(id: String, secs: float) -> bool:
	return Game.has(id) and left(id) + secs <= MAX_AHEAD + 1.0


static func cost_for(ids: Array, secs: float) -> int:
	var n := 0
	for id in ids:
		if can_pay(id, secs):
			n += price(id, secs)
	return n


## Paye les employés choisis pour « secs » de travail. Renvoie le prix payé, 0 si rien n'est payé.
static func pay(ids: Array, secs: float) -> int:
	var cost := cost_for(ids, secs)
	if cost <= 0 or Game.money < cost:
		return 0
	Game.add_money(-cost)
	for id in ids:
		if can_pay(id, secs):
			Game.paid[id] = max(now(), float(Game.paid.get(id, 0.0))) + secs
	Game.add_stat("wages_paid", cost)
	return cost


static func fmt_secs(secs: float) -> String:
	return "1 h" if secs >= HOUR else "%d min" % int(secs / 60.0)


static func fmt_left(id: String) -> String:
	var s := int(left(id))
	return "%d min" % int(ceil(s / 60.0)) if s < 3600 else "%d h %02d" % [s / 3600, (s % 3600) / 60]
