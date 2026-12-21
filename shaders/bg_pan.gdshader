shader_type canvas_item;
// pan نرم UV — بدون جابجایی نود، بدون پارگی
uniform float speed_x = 0.015;
uniform float speed_y = 0.008;
uniform float amp_x = 0.010;
uniform float amp_y = 0.004;

void fragment() {
	vec2 uv = UV;
	uv.x += sin(TIME * speed_x) * amp_x;
	uv.y += sin(TIME * speed_y) * amp_y;
	COLOR = texture(TEXTURE, uv);
}
