class_name Gauge
extends MeshInstance3D
## Barre de chargement animée qui flotte sous le texte d'une machine (remplace les anciens « ## » en texte).

const BAR := Vector2(1.7, 0.31)
const CODE := "
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, shadows_disabled, fog_disabled;
uniform float value = 0.0;
uniform float alpha = 0.0;
uniform float flash = 0.0;
uniform float drop = 0.0;       // décalage vers le bas, sous le texte
uniform float parts = 1.0;      // traits de séparation (nombre d'appuis à faire)
uniform vec2 size = vec2(1.7, 0.31);
const vec3 DARK = vec3(0.075, 0.028, 0.012);
const vec3 CREAM = vec3(1.0, 0.90, 0.70);
const vec3 WARM = vec3(1.0, 0.24, 0.02);
const vec3 GREEN = vec3(0.07, 0.52, 0.04);

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX.y -= drop;
}

void fragment() {
	vec2 p = (UV - 0.5) * size;
	float rad = size.y * 0.5;
	float d = length(vec2(max(abs(p.x) - size.x * 0.5 + rad, 0.0), p.y)) - rad;
	float f = (p.x + size.x * 0.5 - 0.045) / (size.x - 0.09);
	float shine = smoothstep(0.02, 0.05, -p.y) * 0.13;
	float stripes = smoothstep(0.2, 0.26, abs(fract((p.x + p.y) * 3.2 - TIME * 0.9) - 0.5)) * 0.10;     // rayures qui défilent
	float aa = fwidth(d) + 0.0001;
	float shape = 1.0 - smoothstep(-aa, 0.0, d);
	float inner = 1.0 - smoothstep(-aa, 0.0, d + 0.04);
	float on = value <= 0.002 ? 0.0 : (value >= 0.998 ? 1.0 : 1.0 - smoothstep(value - 0.008, value + 0.002, f));
	vec3 fill = mix(WARM, GREEN, smoothstep(0.35, 0.9, value)) + shine + stripes;
	vec3 col = mix(DARK, fill, on);
	if (parts > 1.5) {
		float k = fract(f * parts);
		float edge = min(k, 1.0 - k) / parts * size.x;
		col = mix(col, DARK, (1.0 - smoothstep(0.008, 0.02, edge)) * step(0.02, f) * step(f, 0.98));
	}
	col = mix(CREAM, col, inner);
	ALBEDO = mix(col, vec3(1.0), flash * 0.75);
	ALPHA = shape * alpha;
}
"

static var _shader: Shader

var mat: ShaderMaterial
var text: Label3D            # texte au-dessus de la barre
var target := -1.0           # valeur voulue (0 à 1), négative = cachée
var _shown := 0.0
var _alpha := 0.0
var _flash := 0.0
var _age := 0.0


## Barre sous un texte flottant. parts : nombre d'appuis nécessaires (1 = chargement continu).
static func under(label: Label3D, parts: int = 1) -> Gauge:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
	var g := Gauge.new()
	var m := QuadMesh.new()
	m.size = BAR
	g.mesh = m
	g.mat = ShaderMaterial.new()
	g.mat.shader = _shader
	g.mat.render_priority = 6
	g.mat.set_shader_parameter("size", BAR)
	g.mat.set_shader_parameter("parts", float(parts))
	g.material_override = g.mat
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.extra_cull_margin = 2.0
	g.text = label
	label.get_parent().add_child(g)
	g.position = label.position
	return g


## v : 0 à 1. Négatif : la jauge disparaît en douceur.
func put(v: float) -> void:
	target = minf(v, 1.0)


func _process(delta: float) -> void:
	_age += delta
	if target < 0.0 and _alpha <= 0.0:
		# Dessinée (invisible) un court instant au départ : la carte graphique la prépare sans à-coup
		if visible and _age > 0.5:
			visible = false
		return
	visible = true
	if target >= 0.0:
		if _alpha <= 0.0:
			_shown = target
		elif target < _shown - 0.05:
			_flash = 1.0 if _shown > 0.6 else 0.0     # un produit vient de sortir : petit éclat
			_shown = target
		else:
			_shown = lerpf(_shown, target, 1.0 - exp(-18.0 * delta))
	_alpha = move_toward(_alpha, 1.0 if target >= 0.0 else 0.0, delta * 7.0)
	_flash = move_toward(_flash, 0.0, delta * 4.0)
	mat.set_shader_parameter("value", _shown)
	mat.set_shader_parameter("alpha", _alpha)
	mat.set_shader_parameter("flash", _flash)
	if text != null:
		var lines := text.text.count("\n") + 1
		mat.set_shader_parameter("drop", lines * text.font_size * 0.0068 + 0.22)
