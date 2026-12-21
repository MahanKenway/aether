shader_type canvas_item;

// تایل کف زمین از شیت Rosaceae
uniform sampler2D sheet : source_color, filter_nearest;
// مختصات منطقه تایل در شیت (پیکسل)
uniform vec4 region := vec4(80.0, 672.0, 48.0, 48.0);
// تعداد تکرار در هر محور
uniform vec2 repeat_count := vec2(16.0, 12.0);

void fragment() {
	vec2 sheet_size = vec2(textureSize(sheet, 0));
	vec2 region_uv_min = region.xy / sheet_size;
	vec2 region_uv_size = region.zw / sheet_size;
	vec2 tiled_uv = region_uv_min + fract(UV * repeat_count) * region_uv_size;
	COLOR = texture(sheet, tiled_uv);
}
