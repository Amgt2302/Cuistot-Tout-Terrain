class_name Gnome
extends Station
## Easter egg de la campagne : un gnome de jardin caché derrière les arbres de la forêt.
## Le tapoter 5 fois : il saute, rigole et donne un succès secret.

var hits := 0
var model: Node3D
var found := false


func _ready() -> void:
	tap_radius = 0.9
	model = Beach.bottle() if WorldSkin.beach() else (Desert.talking_cactus() if WorldSkin.desert() else (Arctic.snowman() if WorldSkin.arctic() else (Japan.lucky_cat() if WorldSkin.japan() else (City.gnome() if WorldSkin.city() else Props.gnome()))))
	add_child(model)
	Models.merge_parts(model)
	label = Models.label(self, "", Vector3(0, 1.4, 0), 34, Color("fff3c4"))
	found = Game.has("ach_gnome")


func _lines() -> Array:
	if WorldSkin.desert():
		return ["Psst... chef ! Par ici !", "Ouf, enfin de la visite...", "Personne ne vient jamais au fond du canyon.", "Il fait chaud, hein ? Tu vas cuire !", "Tiens, prends mon sombrero !"]
	if WorldSkin.arctic():
		return ["Brrr... salut chef !", "Tu n'aurais pas une écharpe ?", "Ma carotte me gratte le nez...", "Il fait froid, couvre-toi !", "Tiens, prends mon bonnet !"]
	if WorldSkin.japan():
		return ["Miaou !", "Je porte bonheur, tu sais...", "Ma patte salue les clients.", "Encore une caresse ?", "Tiens, un bandeau de cuisinier !"]
	if WorldSkin.city():
		return ["Ciao, chef !", "Mamma mia, quelle chaleur !", "Une petite part de pizza ?", "Bellissimo !", "Tiens, mon canotier de gondolier !"]
	if WorldSkin.beach():
		return ["Glou glou...", "Un message à l'intérieur ?", "« Le trésor est sur ta tête »", "Ho hisse !", "Une bouée... sur la tête !"]
	return ["Hé !", "Hihi !", "Arrête ça !", "Ha ha ha !", "Tiens, mon chapeau de paille !"]


func _process(_delta: float) -> void:
	# Plage : la bouteille flotte et tangue dans l'eau
	if WorldSkin.beach() and model != null:
		var tt := Time.get_ticks_msec() / 1000.0
		position.y = 0.02 + sin(tt * 1.6) * 0.04
		rotation.z = sin(tt * 1.1) * 0.15


func can_tap() -> bool:
	return true


func on_tap() -> void:
	hits += 1
	var w := model.create_tween()
	w.tween_property(model, "position:y", 0.35, 0.12).set_ease(Tween.EASE_OUT)
	w.parallel().tween_property(model, "rotation:y", model.rotation.y + TAU, 0.3)
	w.tween_property(model, "position:y", 0.0, 0.15).set_ease(Tween.EASE_IN)
	Sfx.play("pop", 0.0, 0.3, global_position)
	label.text = _lines()[min(hits - 1, 4)]
	if hits >= 5 and not found:
		found = true
		Game.add_stat("gnome")
		Models.puff(main, global_position + Vector3(0, 0.8, 0))
	if hits >= 5 and Hats.give_world_hat():
		var h: Dictionary = Hats.info(Game.hat)
		main.player.set_hat(Game.hat)
		Sfx.play("ach")
		main.ui.show_banner("Nouveau chapeau : " + String(h["name"]) + " !", "Tu le portes déjà. Change de tenue au panneau-menu (onglet Tenue).")
	if hits >= 5:
		hits = 0
