shader_type canvas_item;
render_mode blend_mix;

// آب پیکسلی ملایم — Aether
uniform vec4 deep: source_color = vec4(0.18, 0.32, 0.55, 1.0);
uniform vec4 shallow: source_color = vec4(0.45, 0.70, 0.90, 1.0);
uniform float speed = 0.8;
uniform float wave_scale = 6.0;

void fragment() {
	vec2 uv = UV * wave_scale;
	float w = sin(uv.x * 3.0 + TIME * speed) * 0.5 + sin(uv.y * 2.0 + TIME * speed * 1.3) * 0.5;
	float t = 0.5 + 0.5 * w;
	vec3 col = mix(deep.rgb, shallow.rgb, t);
	COLOR = vec4(col, 1.0);
}
