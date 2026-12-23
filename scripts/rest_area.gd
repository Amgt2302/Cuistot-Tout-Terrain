class_name RestArea
extends Node3D
## Coin repos de l'équipe (en haut à gauche, après la terrasse) : hamacs et tapis.
## Les employés dont l'heure payée est finie viennent y dormir. Zone « PAYER L'ÉQUIPE » pour les relancer.

const POS := Vector3(-21.8, 0, -14.6)
const PAY_OFF := Vector3(3.2, 0, 3.0)
## Place de chaque employé (en local) : 3 hamacs au fond, 2 tapis devant.
const SPOTS := {
	"employee": Vector3(-2.6, 0.7, -2.6), "runner": Vector3(0.0, 0.7, -2.6), "runner2": Vector3(2.6, 0.7, -2.6),
	"cashier": Vector3(-1.9, 0.06, 0.7), "rancher": Vector3(1.0, 0.06, 0.7),
}

## Orientation d'un dormeur : couché dans la longueur du hamac ou du tapis, la tête côté oreiller (à gauche).
const LIE_YAW := PI / 2.0
## L'animation couchée part des pieds : on décale le dormeur vers les pieds pour le centrer.
const LIE_SHIFT := Vector3(0.55, 0, 0)

var label: Label3D
var pay_zone: Vector3


func _ready() -> void:
	position = POS
	var cloths := [Color("e0443a"), Color("3a7bd5"), Color("f2a33a")]
	var k := 0
	for id in ["employee", "runner", "runner2"]:
		_hammock(SPOTS[id] - Vector3(0, SPOTS[id].y, 0), cloths[k])
		k += 1
	_rug(SPOTS["cashier"] - Vector3(0, 0.06, 0), Color("b84a7a"), Color("f6d36b"))
	_rug(SPOTS["rancher"] - Vector3(0, 0.06, 0), Color("4f8a5b"), Color("f4f1ea"))
	# Petit panneau
	Models.cyl(self, 0.06, 1.3, Color("8a5a2b"), Vector3(-3.9, 0.65, 0.9))
	Models.box(self, Vector3(1.3, 0.5, 0.08), Color("c98b4f"), Vector3(-3.9, 1.25, 0.9))
	Models.label(self, "COIN REPOS", Vector3(-3.9, 1.8, 0.9), 34)
	Models.zone_pad(self, PAY_OFF, "PAYER L'ÉQUIPE")
	pay_zone = POS + PAY_OFF
	label = Models.label(self, "", PAY_OFF + Vector3(0, 1.6, 0), 40)


func _hammock(p: Vector3, c: Color) -> void:
	for dx in [-1.05, 1.05]:
		Models.cyl(self, 0.08, 1.3, Color("8a5a2b"), p + Vector3(dx, 0.65, 0))
	# Toile un peu creusée : trois bandes
	Models.box(self, Vector3(0.75, 0.05, 0.75), c, p + Vector3(0, 0.55, 0))
	Models.box(self, Vector3(0.5, 0.05, 0.75), c.lightened(0.25), p + Vector3(-0.6, 0.66, 0), Vector3(0, 0, -0.35))
	Models.box(self, Vector3(0.5, 0.05, 0.75), c.lightened(0.25), p + Vector3(0.6, 0.66, 0), Vector3(0, 0, 0.35))
	for dx in [-0.88, 0.88]:
		Models.box(self, Vector3(0.3, 0.02, 0.02), Color("f4f1ea"), p + Vector3(dx, 0.85, 0), Vector3(0, 0, 0.5 if dx > 0 else -0.5))


func _rug(p: Vector3, c: Color, border: Color) -> void:
	Models.box(self, Vector3(1.9, 0.03, 1.2), border, p + Vector3(0, 0.015, 0))
	Models.box(self, Vector3(1.7, 0.04, 1.0), c, p + Vector3(0, 0.02, 0))
	Models.ball(self, 0.22, Color("f4f1ea"), p + Vector3(-0.7, 0.1, 0), Vector3(1.0, 0.45, 1.4))


func spot(id: String) -> Vector3:
	return POS + SPOTS.get(id, Vector3.ZERO) + LIE_SHIFT


func refresh() -> void:
	var resting := Staff.resting()
	var cost := Staff.bill()
	if Staff.hired().is_empty():
		label.text = WorldSkin.t("COIN REPOS")
	elif cost <= 0:
		label.text = WorldSkin.t("Équipe payée\nencore %s" % _min_left())
	else:
		var txt := "PAYER L'ÉQUIPE"
		if not resting.is_empty():
			txt += "\n%d au repos" % resting.size()
		label.text = WorldSkin.t(txt)
	label.modulate = Color("ffe08a") if not resting.is_empty() else Color.WHITE


func _min_left() -> String:
	var best := ""
	var m := 1e12
	for id in Staff.hired():
		if Staff.left(id) < m:
			m = Staff.left(id)
			best = id
	return Staff.fmt_left(best) if best != "" else ""
