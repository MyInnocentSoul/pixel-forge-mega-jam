shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform int virtual_height : hint_range(64, 512, 1) = 270;
uniform int color_levels : hint_range(2, 32, 1) = 12;
uniform float dither_strength : hint_range(0.0, 1.0, 0.01) = 0.15;

const float BAYER[16] = {
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
};

varying vec4 canvas_modulate;

void vertex() {
	canvas_modulate = COLOR;
}

void fragment() {
	ivec2 texture_size = textureSize(TEXTURE, 0);
	float aspect = float(texture_size.x) / float(texture_size.y);
	float grid_height = float(max(virtual_height, 1));
	vec2 grid = vec2(max(round(grid_height * aspect), 1.0), grid_height);
	vec2 cell = clamp(floor(UV * grid), vec2(0.0), grid - 1.0);
	vec2 sample_uv = (cell + 0.5) / grid;
	ivec2 texel = min(ivec2(sample_uv * vec2(texture_size)), texture_size - 1);
	vec4 source = texelFetch(TEXTURE, texel, 0);

	vec3 rgb = clamp(source.rgb / max(source.a, 0.00001), 0.0, 1.0);
	ivec2 tile = ivec2(mod(cell, 4.0));
	float dither = (BAYER[tile.y * 4 + tile.x] + 0.5) / 16.0 - 0.5;
	float steps = float(max(color_levels - 1, 1));
	vec3 quantized = floor(rgb * steps + 0.5 + dither * dither_strength) / steps;
	quantized = clamp(quantized, 0.0, 1.0);

	float alpha = source.a * canvas_modulate.a;
	COLOR = vec4(quantized * canvas_modulate.rgb * alpha, alpha);
}
