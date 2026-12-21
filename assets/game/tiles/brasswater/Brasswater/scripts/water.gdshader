shader_type canvas_item;
uniform vec2 pixel_dimensions = vec2(3584.0, 2688.0);
void fragment() {
    vec4 base = texture(TEXTURE, UV);
    vec2 p = floor(UV * pixel_dimensions / 3.0);
    float tick = floor(TIME * 4.0);
    float line = step(0.94, sin(p.y * 1.71 + floor(p.x / 7.0) * 0.73 + tick * 0.55));
    base.rgb += vec3(0.025, 0.055, 0.050) * line;
    COLOR = base;
}
