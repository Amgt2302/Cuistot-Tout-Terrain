class_name UnlockPad
extends Node3D
## Zone jaune d'achat : on s'arrête dessus et l'argent part petit à petit.
## La traverser en marchant ne coûte rien. Un appui sur le rond (en étant dedans) paie tout de suite.

## Rayon visible, et rayon de jeu (plus large : on n'a pas besoin de viser).
const R := 0.82
const TRIGGER := 1.05
## Temps à l'arrêt sur la zone avant que le paiement commence (secondes).
const DWELL := 1.0
var id: String = ""
var title: String = ""
var price: int = 0
var label: Label3D
var fill: MeshInstance3D
var wait_disc: MeshInstance3D   # se remplit pendant l'attente à l'arrêt
var hinted := false
var thumb_hinted := false
var t: float = 0.0
var armed: bool = false   # on doit sortir de la zone avant de payer


func _ready() -> void:
	Models.cyl(self, R, 0.05, Color("ffcc33"), Vector3(0, 0.025, 0), Vector3.ZERO, -1.0, 28)
	Models.cyl(self, R * 0.84, 0.06, Color("5a3d1e"), Vector3(0, 0.03, 0), Vector3.ZERO, -1.0, 28)
	fill = Models.cyl(self, R * 0.84, 0.07, Color("7ed957"), Vector3(0, 0.035, 0), Vector3.ZERO, -1.0, 28)
	wait_disc = Models.cyl(self, R * 0.84, 0.064, Color("f2dca6"), Vector3(0, 0.032, 0), Vector3.ZERO, -1.0, 28)
	wait_disc.visible = false
	Models.ground_label(self, "$", Vector3(0, 0.08, 0), 72, Color("ffcc33"))
	label = Models.label(self, "", Vector3(0, 1.4, 0), 40, Color("fff1b8"))
	refresh()


## Attente avant paiement (0..1) : on voit que le rond a bien compris.
func show_wait(f: float) -> void:
	wait_disc.visible = f > 0.05 and f < 1.0
	if wait_disc.visible:
		wait_disc.scale = Vector3(f, 1, f)


func paid() -> int:
	return int(Game.pad_paid.get(id, 0))


var portal := false


func remaining() -> int:
	return max(0, price - paid())


func refresh() -> void:
	if price <= 0:
		fill.scale = Vector3.ONE * 0.001
		label.text = ("%s\nENTRE !" % title) if portal else WorldSkin.t("%s\nBIENTÔT !" % title)
		return
	var f: float = clamp(float(paid()) / float(price), 0.0, 1.0)
	fill.scale = Vector3(max(f, 0.001), 1, max(f, 0.001))
	label.text = WorldSkin.t("%s\n%s $" % [title, GameUI.fmt(remaining())])


func _process(delta: float) -> void:
	t += delta
	label.position.y = 1.4 + sin(t * 2.5) * 0.08
