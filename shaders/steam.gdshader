shader_type canvas_item;
render_mode blend_mix;

// بخار/دود ملایم پیکسلی — Aether
uniform vec4 tint: source_color = vec4(0.85, 0.88, 0.95, 0.35);
uniform float speed = 0.4;
uniform float scale_uv = 4.0;
uniform float strength = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p *= 2.0;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 uv = UV * scale_uv;
	uv.y -= TIME * speed;
	float n = fbm(uv);
	float mask = smoothstep(0.35, 0.75, n) * strength;
	COLOR = vec4(tint.rgb, tint.a * mask * texture(TEXTURE, UV).a);
}
