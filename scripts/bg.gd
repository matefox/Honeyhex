class_name Bg
extends ColorRect
## Ekran arka planı: bal renkli geçiş + soluk petek deseni (ekran kartında çizilir) + uçuşan polenler

const SHADER := """
shader_type canvas_item;
uniform vec4 top_color : source_color;
uniform vec4 bottom_color : source_color;
uniform vec2 rect_size = vec2(1080.0, 1920.0);
uniform float cell = 90.0;
uniform float line_alpha = 0.07;

const vec2 S = vec2(1.0, 1.7320508);

float hex_dist(vec2 p) {
	p = abs(p);
	return max(dot(p, S * 0.5), p.x);
}

void fragment() {
	vec4 col = mix(top_color, bottom_color, UV.y);
	vec2 uv = UV * rect_size / (cell * 1.7320508);
	vec4 hc = floor(vec4(uv, uv - vec2(0.5, 1.0)) / S.xyxy) + 0.5;
	vec4 h = vec4(uv - hc.xy * S, uv - (hc.zw + 0.5) * S);
	vec2 p = dot(h.xy, h.xy) < dot(h.zw, h.zw) ? h.xy : h.zw;
	float d = hex_dist(p);
	float px = 2.5 / (cell * 1.7320508);
	float line = smoothstep(0.5 - px * 1.6, 0.5 - px * 0.4, d);
	col.rgb = mix(col.rgb, vec3(1.0), line * line_alpha);
	COLOR = col;
}
"""

var top_color := Pal.BG_TOP:
	set(v):
		top_color = v
		_apply()
var bottom_color := Pal.BG_BOTTOM:
	set(v):
		bottom_color = v
		_apply()

var mat: ShaderMaterial
var motes: Motes
var line_alpha := 0.07


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER
	mat = ShaderMaterial.new()
	mat.shader = sh
	material = mat


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_apply)
	motes = Motes.new()
	add_child(motes)
	_apply()


func _apply() -> void:
	if mat == null:
		return
	mat.set_shader_parameter("top_color", top_color)
	mat.set_shader_parameter("bottom_color", bottom_color)
	mat.set_shader_parameter("line_alpha", line_alpha)
	mat.set_shader_parameter("rect_size", size if size.x > 0 else Vector2(1080, 1920))


## Bölge teması: 0 = varsayılan (bal), 1 Çiçek Bahçesi, 2 Ayçiçeği Tarlası, 3 Lavanta Vadisi, 4 Gece Bahçesi
static var THEMES := {
	0: [Color("#FFF3D1"), Color("#FFC861"), 0.07, "pollen"],
	1: [Color("#FFF0F3"), Color("#FFB8C9"), 0.08, "pollen"],
	2: [Color("#FBFFD9"), Color("#A8D86B"), 0.08, "pollen"],
	3: [Color("#F4EBFF"), Color("#B79BE8"), 0.09, "pollen"],
	4: [Color("#2E3A78"), Color("#11163A"), 0.05, "stars"],
}


func apply_world(world: int, winter: bool = false) -> void:
	var th: Array = THEMES.get(world, THEMES[0])
	line_alpha = th[2]
	top_color = th[0]
	bottom_color = th[1]
	motes.mode = "snow" if winter and th[3] == "pollen" else th[3]
