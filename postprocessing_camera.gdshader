shader_type canvas_item;
render_mode unshaded;

uniform sampler2D scene_color : hint_screen_texture, repeat_disable, filter_nearest;
uniform float virtual_height : hint_range(80.0, 480.0, 1.0) = 240.0;
uniform float dither_strength : hint_range(0.0, 1.0) = 0.5;
uniform int color_levels : hint_range(2, 32, 1) = 8;

const float BAYER[16] = {
	0.0,  8.0,  2.0, 10.0,
	12.0, 4.0, 14.0,  6.0,
	3.0, 11.0,  1.0,  9.0,
	15.0, 7.0, 13.0,  5.0
};

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 grid = vec2(round(virtual_height * aspect), virtual_height);
	vec2 pixel = floor(SCREEN_UV * grid);
	vec2 sample_uv = (pixel + 0.5) / grid;
	vec3 rgb = textureLod(scene_color, sample_uv, 0.0).rgb;

	ivec2 tile = ivec2(mod(pixel, 4.0));
	float dither = (BAYER[tile.y * 4 + tile.x] + 0.5) / 16.0 - 0.5;
	float steps = float(color_levels - 1);
	vec3 quantized = floor(rgb * steps + 0.5 + dither * dither_strength) / steps;
	COLOR = vec4(clamp(quantized, 0.0, 1.0), 1.0);
}